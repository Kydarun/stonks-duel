<?php

namespace App\Filament\Resources;

use App\Models\GameMatch;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables;
use Filament\Tables\Table;

class MatchResource extends Resource
{
    protected static ?string $model = GameMatch::class;

    protected static string|\BackedEnum|null $navigationIcon = 'heroicon-o-trophy';

    protected static string|\UnitEnum|null $navigationGroup = 'Game Operations';

    public static function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Forms\Components\Select::make('status')
                    ->options([
                        'MATCHMAKING' => 'MATCHMAKING',
                        'PREPARATION' => 'PREPARATION',
                        'TRADING' => 'TRADING',
                        'COMPLETED' => 'COMPLETED',
                    ])
                    ->required(),
                Forms\Components\TextInput::make('arena')
                    ->maxLength(255)
                    ->default('THE BASEMENT GARAGE'),
                Forms\Components\TextInput::make('current_turn')
                    ->numeric()
                    ->required(),
                Forms\Components\TextInput::make('max_turns')
                    ->numeric()
                    ->required(),
                Forms\Components\TextInput::make('warmup_steps')
                    ->numeric()
                    ->required(),
                Forms\Components\Textarea::make('scorecard')
                    ->formatStateUsing(fn ($state) => is_array($state) ? json_encode($state, JSON_PRETTY_PRINT) : $state)
                    ->dehydrateStateUsing(fn ($state) => is_string($state) && $state !== '' ? json_decode($state, true) : null)
                    ->rows(6)
                    ->columnSpanFull(),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('id')->weight('bold')->label('Match UUID')->searchable()->copyable(),
                Tables\Columns\TextColumn::make('status')
                    ->badge()
                    ->color(fn (string $state): string => match ($state) {
                        'MATCHMAKING' => 'warning',
                        'PREPARATION' => 'info',
                        'TRADING' => 'success',
                        'COMPLETED' => 'gray',
                        default => 'gray',
                    }),
                Tables\Columns\TextColumn::make('arena')->searchable(),
                Tables\Columns\TextColumn::make('current_turn')->label('Turn'),
                Tables\Columns\TextColumn::make('max_turns'),
                Tables\Columns\TextColumn::make('warmup_steps'),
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
            'index' => MatchResource\Pages\ListMatches::route('/'),
            'edit' => MatchResource\Pages\EditMatch::route('/{record}/edit'),
        ];
    }
}
