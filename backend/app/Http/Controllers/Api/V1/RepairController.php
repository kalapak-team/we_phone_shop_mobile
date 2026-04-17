<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreRepairRequest;
use App\Http\Resources\V1\RepairResource;
use App\Http\Traits\ApiResponse;
use App\Models\RepairRequest;
use App\Models\RepairStatusHistory;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class RepairController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $repairs = $request->user()
            ->repairRequests()
            ->with('technician')
            ->when($request->filled('status'), fn($q) => $q->where('status', $request->status))
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            RepairResource::collection($repairs),
            'Repair requests retrieved successfully',
            200,
            [
                'current_page' => $repairs->currentPage(),
                'last_page' => $repairs->lastPage(),
                'per_page' => $repairs->perPage(),
                'total' => $repairs->total(),
            ]
        );
    }

    public function store(StoreRepairRequest $request)
    {
        $repair = RepairRequest::create([
            'user_id' => $request->user()->id,
            'job_number' => 'RPR-' . strtoupper(Str::random(8)),
            'device_type' => $request->device_type,
            'device_brand' => $request->device_brand,
            'device_model' => $request->device_model,
            'serial_number' => $request->serial_number,
            'issue_description' => $request->issue_description,
            'status' => 'received',
            'received_at' => now(),
        ]);

        RepairStatusHistory::create([
            'repair_request_id' => $repair->id,
            'status' => 'received',
            'comment' => 'Repair request submitted',
            'changed_by' => $request->user()->id,
        ]);

        return $this->success(new RepairResource($repair), 'Repair request created successfully', 201);
    }

    public function show(string $jobNumber, Request $request)
    {
        $repair = $request->user()
            ->repairRequests()
            ->where('job_number', $jobNumber)
            ->with(['technician', 'statusHistories.changedByUser'])
            ->firstOrFail();

        return $this->success(new RepairResource($repair));
    }

    public function cancel(string $jobNumber, Request $request)
    {
        $repair = $request->user()
            ->repairRequests()
            ->where('job_number', $jobNumber)
            ->firstOrFail();

        if (!in_array($repair->status, ['received', 'diagnosing'])) {
            return $this->error('This repair request cannot be cancelled', 400);
        }

        $repair->update(['status' => 'cancelled']);

        RepairStatusHistory::create([
            'repair_request_id' => $repair->id,
            'status' => 'cancelled',
            'comment' => 'Cancelled by customer',
            'changed_by' => $request->user()->id,
        ]);

        return $this->success(new RepairResource($repair->fresh('technician')), 'Repair request cancelled');
    }
}
