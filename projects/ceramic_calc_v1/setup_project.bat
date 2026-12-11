@echo off

echo Membuat struktur folder CeramiCalc V1...

if not exist lib (
    echo Folder lib tidak ditemukan!
    pause
    exit /b
)

cd lib

mkdir theme 2>nul
mkdir utils 2>nul
mkdir widgets 2>nul
mkdir screens 2>nul
mkdir screens\kadar_air 2>nul
mkdir screens\shrinkage 2>nul
mkdir screens\blend_slip 2>nul
mkdir assets
mkdir assets\icon
type nul > theme\lab_theme.dart
type nul > utils\calc_helper.dart
type nul > widgets\app_drawer.dart
type nul > screens\kadar_air\kadar_air_residu_screen.dart
type nul > screens\shrinkage\shrinkage_screen.dart
type nul > screens\blend_slip\blend_slip_screen.dart
type nul > screens\blend_slip\blend_material.dart

cd ..

echo.
echo Struktur folder berhasil dibuat.
pause