<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\ContactResource;
use App\Http\Traits\ApiResponse;
use App\Models\Contact;
use Illuminate\Http\Request;

class ContactController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $contacts = Contact::query()
            ->when($request->has('is_read'), fn($q) => $q->where('is_read', $request->boolean('is_read')))
            ->when($request->filled('search'), function ($q) use ($request) {
                $search = $request->search;
                $q->where(
                    fn($q2) => $q2->where('name', 'like', "%{$search}%")
                        ->orWhere('email', 'like', "%{$search}%")
                        ->orWhere('subject', 'like', "%{$search}%")
                );
            })
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            ContactResource::collection($contacts),
            'Contacts retrieved successfully',
            200,
            [
                'current_page' => $contacts->currentPage(),
                'last_page' => $contacts->lastPage(),
                'per_page' => $contacts->perPage(),
                'total' => $contacts->total(),
                'unread_count' => Contact::unread()->count(),
            ]
        );
    }

    public function show(Contact $contact)
    {
        return $this->success(new ContactResource($contact));
    }

    public function markRead(Contact $contact)
    {
        $contact->update(['is_read' => true]);

        return $this->success(new ContactResource($contact->fresh()), 'Contact marked as read');
    }
}
