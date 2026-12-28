<?php

namespace App\Filament\Resources;

use App\Models\User;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables;
use Filament\Tables\Table;

class UserResource extends Resource
{
    protected static ?string $model = User::class;

    protected static string|\BackedEnum|null $navigationIcon = 'heroicon-o-users';

    protected static string|\UnitEnum|null $navigationGroup = 'Game Operations';

    public static function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Forms\Components\TextInput::make('name')
                    ->required()
                    ->maxLength(255),
                Forms\Components\TextInput::make('email')
                    ->email()
                    ->required()
                    ->maxLength(255),
                Forms\Components\Select::make('avatar')
                    ->options([
                        'avatar_bull_runner' => 'Bull Runner',
                        'avatar_bear_raider' => 'Bear Raider',
                    ])
                    ->default('avatar_bull_runner')
                    ->required(),
                Forms\Components\TextInput::make('coins')
                    ->numeric()
                    ->default(0)
                    ->required(),
                Forms\Components\TextInput::make('gems')
                    ->numeric()
                    ->default(0)
                    ->required(),
                Forms\Components\TextInput::make('trophies')
                    ->numeric()
                    ->default(0)
                    ->required(),
                Forms\Components\TextInput::make('level')
                    ->numeric()
                    ->minValue(1)
                    ->default(1)
                    ->required(),
                Forms\Components\TextInput::make('xp')
                    ->numeric()
                    ->minValue(0)
                    ->default(0)
                    ->required(),
                Forms\Components\Toggle::make('is_guest')
                    ->label('Guest Account')
                    ->default(false),
                Forms\Components\TextInput::make('google_id')
                    ->label('Google ID')
                    ->disabled()
                    ->maxLength(255),
                Forms\Components\DateTimePicker::make('email_verified_at'),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('name')->weight('bold')->searchable()->sortable(),
                Tables\Columns\TextColumn::make('email')->searchable(),
                Tables\Columns\TextColumn::make('avatar')->badge(),
                Tables\Columns\TextColumn::make('level')->sortable(),
                Tables\Columns\TextColumn::make('trophies')->sortable(),
                Tables\Columns\TextColumn::make('coins')->sortable(),
                Tables\Columns\TextColumn::make('gems')->sortable(),
                Tables\Columns\IconColumn::make('is_guest')->label('Guest')->boolean(),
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
            'index' => UserResource\Pages\ListUsers::route('/'),
            'edit' => UserResource\Pages\EditUser::route('/{record}/edit'),
        ];
    }
}
