<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Embed extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'platform_id',
        'title',
        'embed_code',
        'description',
    ];

    public function platform()
    {
        return $this->belongsTo(Platform::class);
    }

    /**
     * Return embed HTML without redundant allowfullscreen when allow already grants fullscreen.
     */
    public function getRenderedEmbedCodeAttribute(): string
    {
        $html = (string) $this->embed_code;

        return preg_replace_callback('/<iframe\b[^>]*>/i', function (array $matches): string {
            $tag = $matches[0];

            if (preg_match('/\ballow\s*=\s*(["\'])[^"\']*\bfullscreen\b[^"\']*\1/i', $tag)) {
                $tag = preg_replace('/\s+\ballowfullscreen(?:\s*=\s*(["\'])[^"\']*\1|\s*=\s*[^\s>]+)?/i', '', $tag);
            }

            return $tag;
        }, $html) ?? $html;
    }
}
