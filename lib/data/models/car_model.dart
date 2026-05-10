import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class CarModel {
  final String id;
  final String name;
  final String description;
  final int price;
  final double speed;
  final double handling;
  final double nitroCapacity;
  final Color primaryColor;
  final Color accentColor;
  final bool isDefault;

  const CarModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.speed,
    required this.handling,
    required this.nitroCapacity,
    required this.primaryColor,
    required this.accentColor,
    this.isDefault = false,
  });
}

class CarRepository {
  CarRepository._();

  static const List<CarModel> allCars = [
    CarModel(
      id: 'neon_blade',
      name: 'NEON BLADE',
      description: 'The starter racer. Balanced and reliable.',
      price: 0,
      speed: 0.6,
      handling: 0.7,
      nitroCapacity: 0.5,
      primaryColor: AppColors.neonCyan,
      accentColor: AppColors.neonPurple,
      isDefault: true,
    ),
    CarModel(
      id: 'cyber_viper',
      name: 'CYBER VIPER',
      description: 'Precision machine. Superior handling.',
      price: 5000,
      speed: 0.7,
      handling: 0.9,
      nitroCapacity: 0.6,
      primaryColor: AppColors.neonGreen,
      accentColor: AppColors.neonCyan,
    ),
    CarModel(
      id: 'ghost_runner',
      name: 'GHOST RUNNER',
      description: 'Blazing speed. Built for velocity.',
      price: 10000,
      speed: 0.95,
      handling: 0.5,
      nitroCapacity: 0.7,
      primaryColor: AppColors.textPrimary,
      accentColor: AppColors.neonPink,
    ),
    CarModel(
      id: 'plasma_storm',
      name: 'PLASMA STORM',
      description: 'Nitro beast. Maximum boost duration.',
      price: 15000,
      speed: 0.8,
      handling: 0.65,
      nitroCapacity: 1.0,
      primaryColor: AppColors.neonOrange,
      accentColor: AppColors.neonYellow,
    ),
    CarModel(
      id: 'void_striker',
      name: 'VOID STRIKER',
      description: 'The ultimate racer. Master of all.',
      price: 30000,
      speed: 1.0,
      handling: 0.85,
      nitroCapacity: 0.9,
      primaryColor: AppColors.neonPurple,
      accentColor: AppColors.neonPink,
    ),
  ];

  static CarModel getById(String id) {
    return allCars.firstWhere(
      (c) => c.id == id,
      orElse: () => allCars.first,
    );
  }
}
