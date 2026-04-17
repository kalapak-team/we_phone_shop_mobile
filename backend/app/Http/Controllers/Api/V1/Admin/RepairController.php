<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateRepairStatusRequest;
use App\Http\Resources\V1\RepairResource;
use App\Http\Traits\ApiResponse;
use App\Models\RepairRequest;
use App\Models\RepairStatusHistory;
use Illuminate\Http\Request;

class RepairController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $repairs = RepairRequest::query()
            ->with(['user', 'technician'])
            ->when($request->filled('status'), fn($q) => $q->where('status', $request->status))
            ->when($request->filled('search'), function ($q) use ($request) {
                $search = $request->search;
                $q->where(
                    fn($q2) => $q2->where('job_number', 'like', "%{$search}%")
                        ->orWhere('device_model', 'like', "%{$search}%")
                        ->orWhereHas('user', fn($q3) => $q3->where('full_name', 'like', "%{$search}%"))
                );
            })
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

    public function show(string $jobNumber)
    {
        $repair = RepairRequest::where('job_number', $jobNumber)
            ->with(['user', 'technician', 'statusHistories.changedByUser'])
            ->firstOrFail();

        return $this->success(new RepairResource($repair));
    }

    public function updateStatus(string $jobNumber, UpdateRepairStatusRequest $request)
    {
        $repair = RepairRequest::where('job_number', $jobNumber)->firstOrFail();

        $data = ['status' => $request->status];

        if ($request->filled('diagnosis')) {
            $data['diagnosis'] = $request->diagnosis;
        }
        if ($request->filled('estimated_cost')) {
            $data['estimated_cost'] = $request->estimated_cost;
        }
        if ($request->filled('final_cost')) {
            $data['final_cost'] = $request->final_cost;
        }
        if ($request->status === 'completed') {
            $data['completed_at'] = now();
        }
        if ($request->status === 'delivered') {
            $data['delivered_at'] = now();
        }

        $repair->update($data);

        RepairStatusHistory::create([
            'repair_request_id' => $repair->id,
            'status' => $request->status,
            'comment' => $request->comment,
            'changed_by' => $request->user()->id,
        ]);

        $repair->load(['user', 'technician', 'statusHistories.changedByUser']);

        return $this->success(new RepairResource($repair), 'Repair status updated successfully');
    }

    public function assign(string $jobNumber, Request $request)
    {
        $request->validate([
            'technician_id' => ['required', 'uuid', 'exists:users,id'],
        ]);

        $repair = RepairRequest::where('job_number', $jobNumber)->firstOrFail();
        $repair->update(['technician_id' => $request->technician_id]);

        RepairStatusHistory::create([
            'repair_request_id' => $repair->id,
            'status' => $repair->status,
            'comment' => 'Technician assigned',
            'changed_by' => $request->user()->id,
        ]);

        $repair->load(['user', 'technician', 'statusHistories.changedByUser']);

        return $this->success(new RepairResource($repair), 'Technician assigned successfully');
    }
}
