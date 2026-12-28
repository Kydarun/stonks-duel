<?php

namespace App\Filament\Resources\TrajectoryTemplateResource\Pages;

use App\Filament\Resources\TrajectoryTemplateResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditTrajectoryTemplate extends EditRecord
{
    protected static string $resource = TrajectoryTemplateResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
