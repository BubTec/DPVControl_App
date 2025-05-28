package com.bubtec.dpvcontrolapp.ui.theme

import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.ui.graphics.Color

// Dark theme colors with blue accents
val DarkBlueColorScheme = darkColorScheme(
    primary = Color(0xFF2196F3),          // Blue
    primaryContainer = Color(0xFF1976D2), // Dark Blue
    secondary = Color(0xFF64B5F6),        // Light Blue
    background = Color.Black,
    surface = Color.Black,
    error = Color(0xFFCF6679),
    onPrimary = Color.White,
    onSecondary = Color.Black,
    onBackground = Color.White,
    onSurface = Color.White,
    onError = Color.Black
)

// Light theme colors (not used in this app)
val LightColorScheme = lightColorScheme(
    primary = Color(0xFF2196F3),
    primaryContainer = Color(0xFF1976D2),
    secondary = Color(0xFF64B5F6),
    background = Color.White,
    surface = Color.White,
    error = Color(0xFFB00020),
    onPrimary = Color.White,
    onSecondary = Color.Black,
    onBackground = Color.Black,
    onSurface = Color.Black,
    onError = Color.White
) 