<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Setting;
use Illuminate\Http\Request;

class SettingController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $settings = Setting::query()
            ->when($request->filled('group'), fn($q) => $q->byGroup($request->group))
            ->get()
            ->mapWithKeys(fn($s) => [$s->key => $s->value]);

        return $this->success($settings, 'Settings retrieved successfully');
    }

    public function update(Request $request)
    {
        $request->validate([
            'settings' => ['required', 'array'],
            'settings.*.key' => ['required', 'string'],
            'settings.*.value' => ['nullable', 'string'],
        ]);

        foreach ($request->settings as $item) {
            Setting::updateOrCreate(
                ['key' => $item['key']],
                ['value' => $item['value'], 'group' => $item['group'] ?? 'general']
            );
        }

        return $this->success(null, 'Settings updated successfully');
    }
}
