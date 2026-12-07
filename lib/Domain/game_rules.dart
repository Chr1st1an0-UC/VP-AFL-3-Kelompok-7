class GameRules {
  GameRules._();

  static const int minStat = 0;
  static const int maxStat = 100;

  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;
  static const int sickHungerThreshold = 80;
  static const int sickHappinessThreshold = 10;
  static const int hungryThreshold = 50;
  static const int tiredThreshold = 20;

  static const int teenAgeHours = 24;
  static const int adultAgeHours = 72;
  static const int adultMinCarePoints = 30;

  static const int maxPets = 3;
  static const int minNameLength = 1;
  static const int maxNameLength = 12;
  static const int runAwaySickHours = 24;

  static const int hoursPerDay = 24;
  static const int initialHour = 0;
  static const int skipHours = 1;
  static const int sleepHours = 3;
  static const int allowanceAmount = 20;
  static const String allowanceDescription = 'Uang saku';

  static const int homeHungerPerHour = 10;
  static const int homeHappinessLossPerHour = 5;
  static const int homeEnergyLossPerHour = 5;
  static const int sleepEnergyGainPerHour = 25;
  static const int sleepHungerPerHour = 8;
  static const int expeditionHungerPerHour = 5;
}