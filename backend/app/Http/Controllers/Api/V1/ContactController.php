<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreContactRequest;
use App\Http\Resources\V1\ContactResource;
use App\Http\Traits\ApiResponse;
use App\Models\Contact;

class ContactController extends Controller
{
    use ApiResponse;

    public function store(StoreContactRequest $request)
    {
        $contact = Contact::create($request->validated());

        return $this->success(new ContactResource($contact), 'Message sent successfully', 201);
    }
}
