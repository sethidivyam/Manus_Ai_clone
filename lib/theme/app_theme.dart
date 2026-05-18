import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';
import 'theme_extensions.dart';

abstract class AppTheme {
  static final ThemeData lightTheme = ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.white,
          secondary: AppColors.lightSecondary,
          surface: AppColors.lightBackground,
          onSurface: AppColors.lightPrimary,
          surfaceContainerHigh: AppColors.lightSurface,
          surfaceContainerHighest: AppColors.lightSurfaceVariant,
          outline: AppColors.lightBorder,
          error: AppColors.lightError,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.lightBackground,
          elevation: 0,
          scrolledUnderElevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          titleTextStyle: AppTypography.textTheme.titleMedium?.copyWith(
            color: AppColors.lightPrimary,
          ),
          iconTheme: const IconThemeData(color: AppColors.lightPrimary),
        ),
        textTheme: AppTypography.textTheme.apply(
          bodyColor: AppColors.lightPrimary,
          displayColor: AppColors.lightPrimary,
        ),
        iconTheme: const IconThemeData(
          color: AppColors.lightSecondary,
          size: 20,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.lightBorder,
          thickness: 0.5,
          space: 0,
        ),
        extensions: [
          const ChatThemeExtension(
            userBubbleColor: AppColors.lightUserBubble,
            userBubbleTextColor: AppColors.lightUserBubbleText,
            assistantBubbleColor: AppColors.lightAssistantBubble,
            assistantBubbleTextColor: AppColors.lightAssistantBubbleText,
            inputBackgroundColor: AppColors.lightInputBackground,
            codeBackgroundColor: AppColors.lightCodeBackground,
            accentColor: AppColors.lightAccent,
            borderColor: AppColors.lightBorder,
            surfaceVariantColor: AppColors.lightSurfaceVariant,
          ),
        ],
      );

  static final ThemeData darkTheme = ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.black,
          secondary: AppColors.darkSecondary,
          surface: AppColors.darkBackground,
          onSurface: AppColors.darkPrimary,
          surfaceContainerHigh: AppColors.darkSurface,
          surfaceContainerHighest: AppColors.darkSurfaceVariant,
          outline: AppColors.darkBorder,
          error: AppColors.darkError,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.darkBackground,
          elevation: 0,
          scrolledUnderElevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          titleTextStyle: AppTypography.textTheme.titleMedium?.copyWith(
            color: AppColors.darkPrimary,
          ),
          iconTheme: const IconThemeData(color: AppColors.darkPrimary),
        ),
        textTheme: AppTypography.textTheme.apply(
          bodyColor: AppColors.darkPrimary,
          displayColor: AppColors.darkPrimary,
        ),
        iconTheme: const IconThemeData(
          color: AppColors.darkSecondary,
          size: 20,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.darkBorder,
          thickness: 0.5,
          space: 0,
        ),
        extensions: [
          const ChatThemeExtension(
            userBubbleColor: AppColors.darkUserBubble,
            userBubbleTextColor: AppColors.darkUserBubbleText,
            assistantBubbleColor: AppColors.darkAssistantBubble,
            assistantBubbleTextColor: AppColors.darkAssistantBubbleText,
            inputBackgroundColor: AppColors.darkInputBackground,
            codeBackgroundColor: AppColors.darkCodeBackground,
            accentColor: AppColors.darkAccent,
            borderColor: AppColors.darkBorder,
            surfaceVariantColor: AppColors.darkSurfaceVariant,
          ),
        ],
      );
}
