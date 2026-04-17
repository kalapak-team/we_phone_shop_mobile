<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class BakongKhqrService
{
    private string $baseUrl;
    private string $token;
    private string $receiveAccount;
    private string $merchantName;
    private string $merchantCity;
    private string $currency;
    private int $expiresIn;
    private bool $verifySsl;
    private ?string $caBundle;
    private bool $mockMode;

    public function __construct()
    {
        $config = config('services.bakong');
        $this->baseUrl = $config['base_url'];
        $this->token = $config['token'];
        $this->receiveAccount = $config['receive_account'];
        $this->merchantName = $config['merchant_name'];
        $this->merchantCity = $config['merchant_city'];
        $this->currency = $config['currency'];
        $this->expiresIn = $config['expires_in'];
        $this->verifySsl = (bool) $config['verify_ssl'];
        $this->caBundle = $config['ca_bundle'] ?: null;
        $this->mockMode = (bool) ($config['mock'] ?? false);
    }

    /**
     * Generate a KHQR code for payment.
     */
    public function generateKhqr(float $amount, string $orderNumber): array
    {
        if ($this->mockMode) {
            return $this->generateMockKhqr($amount, $orderNumber);
        }

        $md5Hash = md5($orderNumber . now()->timestamp);

        $payload = [
            'bakongAccountID' => $this->receiveAccount,
            'merchantName' => $this->merchantName,
            'merchantCity' => $this->merchantCity,
            'amount' => $amount,
            'currency' => $this->currency,
            'storeLabel' => $orderNumber,
            'terminalLabel' => 'WePhoneShop',
            'purposeOfTransaction' => "Payment for order {$orderNumber}",
            'md5' => $md5Hash,
        ];

        $httpClient = Http::withHeaders([
            'Authorization' => "Bearer {$this->token}",
            'Content-Type' => 'application/json',
        ]);

        if (!$this->verifySsl) {
            $httpClient = $httpClient->withoutVerifying();
        } elseif ($this->caBundle) {
            $httpClient = $httpClient->withOptions(['verify' => $this->caBundle]);
        }

        $response = $httpClient->post("{$this->baseUrl}/v1/generate_deeplink", $payload);

        if (!$response->successful()) {
            Log::error('Bakong KHQR generation failed', [
                'status' => $response->status(),
                'body' => $response->body(),
                'order' => $orderNumber,
            ]);
            throw new \RuntimeException('Failed to generate KHQR code: ' . $response->body());
        }

        $data = $response->json();

        return [
            'qr_code' => $data['data']['qr'] ?? $data['data']['md5'] ?? null,
            'md5' => $data['data']['md5'] ?? $md5Hash,
            'deeplink' => $data['data']['deeplink'] ?? null,
            'expires_at' => now()->addSeconds($this->expiresIn)->toIso8601String(),
            'amount' => $amount,
            'currency' => $this->currency,
            'merchant_name' => $this->merchantName,
        ];
    }

    /**
     * Check the payment status of a transaction by MD5 hash.
     * Always uses the real Bakong API, even when QR generation is in mock mode.
     * This ensures payment is only confirmed when the bank actually processes it.
     */
    public function checkPaymentStatus(string $md5Hash): array
    {
        $httpClient = Http::withHeaders([
            'Authorization' => "Bearer {$this->token}",
            'Content-Type' => 'application/json',
        ]);

        if (!$this->verifySsl) {
            $httpClient = $httpClient->withoutVerifying();
        } elseif ($this->caBundle) {
            $httpClient = $httpClient->withOptions(['verify' => $this->caBundle]);
        }

        $response = $httpClient->post("{$this->baseUrl}/v1/check_transaction_by_md5", [
            'md5' => $md5Hash,
        ]);

        Log::info('Bakong payment status check', [
            'md5' => $md5Hash,
            'http_status' => $response->status(),
            'response' => $response->json(),
        ]);

        if (!$response->successful()) {
            Log::error('Bakong payment status check failed', [
                'status' => $response->status(),
                'body' => $response->body(),
                'md5' => $md5Hash,
            ]);

            return ['status' => 'error', 'message' => 'Failed to check payment status'];
        }

        $data = $response->json();

        // Bakong returns errorCode 1 with data=null when transaction not found yet
        if (empty($data['data']) || ($data['responseCode'] ?? -1) !== 0) {
            return ['status' => 'pending', 'transaction_id' => null];
        }

        // responseCode 0 with data present = payment confirmed
        return [
            'status' => 'CONFIRMED',
            'transaction_id' => $data['data']['hash'] ?? null,
            'amount' => $data['data']['amount'] ?? null,
            'currency' => $data['data']['currency'] ?? null,
            'from_account' => $data['data']['fromAccountId'] ?? null,
            'to_account' => $data['data']['toAccountId'] ?? null,
            'timestamp' => $data['data']['acknowledgedDateMs'] ?? null,
        ];
    }

    /**
     * Generate a realistic mock KHQR response for development/demo.
     * Produces a valid EMVCo-style KHQR string that renders as a real QR code.
     */
    private function generateMockKhqr(float $amount, string $orderNumber): array
    {
        $merchantName = strtoupper(substr($this->merchantName, 0, 25));
        $city = strtoupper(substr($this->merchantCity, 0, 15));
        $account = $this->receiveAccount;

        // KHQR Individual format (NBC bakong-khqr library spec):
        // Tag 29 = individual account info (tag 30 is for MERCHANT)
        // Sub-tag 00 = bakong account ID directly
        $accountSubtag = '00' . str_pad(strlen($account), 2, '0', STR_PAD_LEFT) . $account;
        $bakongTag = '29' . str_pad(strlen($accountSubtag), 2, '0', STR_PAD_LEFT) . $accountSubtag;

        // Tag 62: Additional data
        // Sub-tag 01=billNumber, 03=storeLabel, 07=terminalLabel, 08=purpose
        $billSubtag = '01' . str_pad(strlen($orderNumber), 2, '0', STR_PAD_LEFT) . $orderNumber;
        $storeSubtag = '03' . str_pad(strlen($orderNumber), 2, '0', STR_PAD_LEFT) . $orderNumber;
        $additionalInner = $billSubtag . $storeSubtag;
        $additionalData = '62' . str_pad(strlen($additionalInner), 2, '0', STR_PAD_LEFT) . $additionalInner;

        // Tag 99: Timestamp — required for dynamic QR (13-digit milliseconds)
        // Sub-tag 00 = creation, sub-tag 01 = expiration
        $creationMs = (string) (int) (microtime(true) * 1000);
        $expirationMs = (string) ((int) (microtime(true) * 1000) + ($this->expiresIn * 1000));
        $tsInner = '00' . str_pad(strlen($creationMs), 2, '0', STR_PAD_LEFT) . $creationMs
            . '01' . str_pad(strlen($expirationMs), 2, '0', STR_PAD_LEFT) . $expirationMs;
        $timestampTag = '99' . str_pad(strlen($tsInner), 2, '0', STR_PAD_LEFT) . $tsInner;

        // KHR has no decimal places
        $amountStr = (string) (int) round($amount);
        $payload = '000201'          // Payload format indicator
            . '010212'               // Point of initiation: 12 = dynamic (per-transaction)
            . $bakongTag
            . '52045999'             // Merchant category code: 5999 (retail stores)
            . '5303116'              // KHR currency (116)
            . '54' . str_pad(strlen($amountStr), 2, '0', STR_PAD_LEFT) . $amountStr
            . '5802KH'               // Country code
            . '59' . str_pad(strlen($merchantName), 2, '0', STR_PAD_LEFT) . $merchantName
            . '60' . str_pad(strlen($city), 2, '0', STR_PAD_LEFT) . $city
            . $additionalData
            . $timestampTag
            . '6304';                // CRC placeholder

        // CRC16-CCITT checksum (standard for EMVCo)
        $crc = $this->crc16($payload);
        $qrString = $payload . strtoupper(str_pad(dechex($crc), 4, '0', STR_PAD_LEFT));

        // The md5 of the QR string is how Bakong tracks payments.
        // When someone scans this QR and pays, Bakong records the transaction
        // against this md5. Our check_transaction_by_md5 poll will find it.
        $md5Hash = md5($qrString);

        Log::info('Bakong KHQR mock generated', [
            'order' => $orderNumber,
            'amount' => $amount,
            'md5' => $md5Hash,
        ]);

        return [
            'qr_code' => $qrString,
            'md5' => $md5Hash,
            'deeplink' => 'bakong://payment?md5=' . $md5Hash,
            'expires_at' => now()->addSeconds($this->expiresIn)->toIso8601String(),
            'amount' => $amount,
            'currency' => $this->currency,
            'merchant_name' => $this->merchantName,
        ];
    }

    /**
     * CRC16-CCITT checksum used in EMVCo QR codes.
     */
    private function crc16(string $data): int
    {
        $crc = 0xFFFF;
        for ($i = 0; $i < strlen($data); $i++) {
            $crc ^= ord($data[$i]) << 8;
            for ($j = 0; $j < 8; $j++) {
                if ($crc & 0x8000) {
                    $crc = ($crc << 1) ^ 0x1021;
                } else {
                    $crc <<= 1;
                }
                $crc &= 0xFFFF;
            }
        }
        return $crc;
    }
}
