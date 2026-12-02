<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ActivityLogResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => (int) $this->id,
            'user_id' => $this->user_id !== null ? (int) $this->user_id : null,
            'user_name' => $this->user?->name ?? 'Sistem',
            'user_role' => $this->user?->role ?? 'system',
            'action' => $this->action,
            'entity_type' => $this->entity_type,
            'entity_id' => (int) $this->entity_id,
            'description' => $this->description,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
