<?php

namespace App\Filament\Resources;

use App\Models\TrajectoryTemplate;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables;
use Filament\Tables\Table;

class TrajectoryTemplateResource extends Resource
{
    protected static ?string $model = TrajectoryTemplate::class;

    protected static string|\BackedEnum|null $navigationIcon = 'heroicon-o-variable';

    protected static string|\UnitEnum|null $navigationGroup = 'Market Data';

    public static function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Forms\Components\TextInput::make('name')
                    ->required()
                    ->maxLength(255),
                Forms\Components\ColorPicker::make('color')
                    ->default('#10B981'),
                Forms\Components\Textarea::make('multipliers')
                    ->formatStateUsing(fn ($state) => is_array($state) ? json_encode($state) : $state)
                    ->dehydrateStateUsing(fn ($state) => is_string($state) && $state !== '' ? json_decode($state, true) : [])
                    ->rows(4)
                    ->columnSpanFull(),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('name')->weight('bold')->searchable()->sortable(),
                Tables\Columns\ColorColumn::make('color'),
                Tables\Columns\TextColumn::make('created_at')->dateTime()->sortable(),
            ])
            ->filters([])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make(),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => TrajectoryTemplateResource\Pages\ListTrajectoryTemplates::route('/'),
            'create' => TrajectoryTemplateResource\Pages\CreateTrajectoryTemplate::route('/create'),
            'edit' => TrajectoryTemplateResource\Pages\EditTrajectoryTemplate::route('/{record}/edit'),
        ];
    }
}
