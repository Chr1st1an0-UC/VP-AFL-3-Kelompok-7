enum ItemType { food, medicine, supplement, toy }
class ItemEffect {
  const ItemEffect(
    this.type, {
    this.hunger = 0,
    this.happiness = 0,
    this.energy = 0,
  });

  final ItemType type;
  final int hunger;
  final int happiness;
  final int energy;
}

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

  static const int sleepRejectEnergy = 90;

static const int playHappinessGain = 15;
static const int playHappinessGainWithBall = 25;
static const int playEnergyCost = 10;
static const int playHungerGain = 5;
static const int playMinEnergy = 15;
static const int playCoinsBaby = 3;
static const int playCoinsTeen = 5;
static const int playCoinsAdult = 8;
static const String playDescription = 'Main';

  static const int adoptCost = 150;
  static const String adoptDescriptionPrefix = 'Adopsi';

  static const int playHappinessGain = 15;
  static const int playBolaHappinessGain = 25;
  static const int playEnergyCost = 10;
  static const int playHungerGain = 5;
  static const int playMinEnergy = 15;
  static const int playCarePointsGain = 1;
  static const int playCoinsBaby = 3;
  static const int playCoinsTeen = 5;
  static const int playCoinsAdult = 8;
  static const String playDescription = 'Main';

  static const int adoptCost = 150;
  static const String adoptDescriptionPrefix = 'Adopsi';

  static const String ballId = 'bola';

  static const int fullHungerThreshold = 10;

  static const Map<String, ItemEffect> itemEffects = {
    'biskuit': ItemEffect(ItemType.food, hunger: -15),
    'ikan': ItemEffect(ItemType.food, hunger: -35),
    'obat': ItemEffect(ItemType.medicine, hunger: -30, happiness: 30),
    'vitamin': ItemEffect(ItemType.supplement, energy: 40),
    'bola': ItemEffect(ItemType.toy),
  };
  static const Map<String, String> itemDisplayNames = {
    'biskuit': 'Biskuit',
    'ikan': 'Ikan Bakar',
    'obat': 'Obat',
    'vitamin': 'Vitamin',
    'bola': 'Bola',
  };
}