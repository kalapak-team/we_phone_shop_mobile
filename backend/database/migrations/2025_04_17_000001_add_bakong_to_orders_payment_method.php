<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration {
    public function up(): void
    {
        // Add 'bakong' to the payment_method enum
        DB::statement("ALTER TABLE orders DROP CONSTRAINT IF EXISTS orders_payment_method_check");
        DB::statement("ALTER TABLE orders ADD CONSTRAINT orders_payment_method_check CHECK (payment_method::text = ANY (ARRAY['cod'::text, 'bank_transfer'::text, 'card'::text, 'wing'::text, 'aba'::text, 'bakong'::text]))");
    }

    public function down(): void
    {
        DB::statement("ALTER TABLE orders DROP CONSTRAINT IF EXISTS orders_payment_method_check");
        DB::statement("ALTER TABLE orders ADD CONSTRAINT orders_payment_method_check CHECK (payment_method::text = ANY (ARRAY['cod'::text, 'bank_transfer'::text, 'card'::text, 'wing'::text, 'aba'::text]))");
    }
};
