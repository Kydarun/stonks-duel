<?php

namespace App\Filament\Resources\TrajectoryTemplateResource\Pages;

use App\Filament\Resources\TrajectoryTemplateResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListTrajectoryTemplates extends ListRecords
{
    protected static string $resource = TrajectoryTemplateResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
