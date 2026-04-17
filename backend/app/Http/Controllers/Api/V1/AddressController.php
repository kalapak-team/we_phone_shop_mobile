<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreAddressRequest;
use App\Http\Requests\Api\V1\UpdateAddressRequest;
use App\Http\Resources\V1\AddressResource;
use App\Http\Traits\ApiResponse;
use App\Models\Address;
use Illuminate\Http\Request;

class AddressController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $addresses = $request->user()
            ->addresses()
            ->latest()
            ->get();

        return $this->success(AddressResource::collection($addresses), 'Addresses retrieved successfully');
    }

    public function store(StoreAddressRequest $request)
    {
        $user = $request->user();

        if ($request->boolean('is_default')) {
            $user->addresses()->update(['is_default' => false]);
        }

        // If this is the first address, make it default
        if ($user->addresses()->count() === 0) {
            $data = array_merge($request->validated(), ['is_default' => true]);
        } else {
            $data = $request->validated();
        }

        $address = $user->addresses()->create($data);

        return $this->success(new AddressResource($address), 'Address created successfully', 201);
    }

    public function show(Address $address, Request $request)
    {
        if ($address->user_id !== $request->user()->id) {
            return $this->error('Unauthorized', 403);
        }

        return $this->success(new AddressResource($address));
    }

    public function update(Address $address, UpdateAddressRequest $request)
    {
        if ($address->user_id !== $request->user()->id) {
            return $this->error('Unauthorized', 403);
        }

        if ($request->boolean('is_default')) {
            $request->user()->addresses()->where('id', '!=', $address->id)->update(['is_default' => false]);
        }

        $address->update($request->validated());

        return $this->success(new AddressResource($address->fresh()), 'Address updated successfully');
    }

    public function destroy(Address $address, Request $request)
    {
        if ($address->user_id !== $request->user()->id) {
            return $this->error('Unauthorized', 403);
        }

        $address->delete();

        return $this->success(null, 'Address deleted successfully');
    }

    public function setDefault(Address $address, Request $request)
    {
        if ($address->user_id !== $request->user()->id) {
            return $this->error('Unauthorized', 403);
        }

        $request->user()->addresses()->update(['is_default' => false]);
        $address->update(['is_default' => true]);

        return $this->success(new AddressResource($address->fresh()), 'Default address set successfully');
    }
}
