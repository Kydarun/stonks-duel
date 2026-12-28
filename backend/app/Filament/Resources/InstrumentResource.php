<?php

namespace App\Filament\Resources;

use App\Models\Instrument;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables;
use Filament\Tables\Table;

class InstrumentResource extends Resource
{
    protected static ?string $model = Instrument::class;

    protected static string|\BackedEnum|null $navigationIcon = 'heroicon-o-presentation-chart-line';

    protected static string|\UnitEnum|null $navigationGroup = 'Market Data';

    public static function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Forms\Components\TextInput::make('name')
                    ->required()
                    ->maxLength(255),
                Forms\Components\TextInput::make('symbol')
                    ->required()
                    ->maxLength(50),
                Forms\Components\Select::make('asset_type')
                    ->options([
                        'Stock' => 'Stock',
                        'Forex' => 'Forex',
                        'Commodity' => 'Commodity',
                        'Crypto' => 'Crypto',
                    ])
                    ->required(),
                Forms\Components\TextInput::make('base_price')
                    ->numeric()
                    ->prefix('$')
                    ->required(),
                Forms\Components\TextInput::make('real_world_equivalent')
                    ->maxLength(255),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('symbol')->weight('bold')->searchable()->sortable(),
                Tables\Columns\TextColumn::make('name')->searchable(),
                Tables\Columns\TextColumn::make('asset_type')
                    ->badge()
                    ->color(fn (string $state): string => match ($state) {
                        'Stock' => 'info',
                        'Forex' => 'success',
                        'Commodity' => 'warning',
                        'Crypto' => 'danger',
                        default => 'gray',
                    }),
                Tables\Columns\TextColumn::make('base_price')->money('USD')->sortable(),
                Tables\Columns\TextColumn::make('real_world_equivalent'),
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
            'index' => InstrumentResource\Pages\ListInstruments::route('/'),
            'create' => InstrumentResource\Pages\CreateInstrument::route('/create'),
            'edit' => InstrumentResource\Pages\EditInstrument::route('/{record}/edit'),
        ];
    }
}
