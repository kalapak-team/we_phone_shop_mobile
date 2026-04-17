<?php

namespace App\Http\Resources\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RepairResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'job_number' => $this->job_number,
            'device_type' => $this->device_type,
            'device_brand' => $this->device_brand,
            'device_model' => $this->device_model,
            'serial_number' => $this->serial_number,
            'issue_description' => $this->issue_description,
            'diagnosis' => $this->diagnosis,
            'estimated_cost' => $this->estimated_cost,
            'final_cost' => $this->final_cost,
            'status' => $this->status,
            'technician' => $this->whenLoaded('technician', fn() => [
                'id' => $this->technician->id,
                'full_name' => $this->technician->full_name,
            ]),
            'status_histories' => $this->whenLoaded(
                'statusHistories',
                fn() =>
                $this->statusHistories->map(fn($h) => [
                    'id' => $h->id,
                    'status' => $h->status,
                    'comment' => $h->comment,
                    'changed_by' => $h->changedByUser?->full_name,
                    'created_at' => $h->created_at?->toISOString(),
                ])
            ),
            'received_at' => $this->received_at?->toISOString(),
            'completed_at' => $this->completed_at?->toISOString(),
            'delivered_at' => $this->delivered_at?->toISOString(),
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
