class KingdomBackgroundHelper {

  // Returns the correct image path based on character level
  static String getImagePath(int level) {
    if (level <= 4)  return 'assets/images/kingdoms/kingdom_hovel.png';
    if (level <= 9)  return 'assets/images/kingdoms/kingdom_village.png';
    if (level <= 14) return 'assets/images/kingdoms/kingdom_town.png';
    if (level <= 19) return 'assets/images/kingdoms/kingdom_keep.png';
    if (level <= 29) return 'assets/images/kingdoms/kingdom_castle.png';
    if (level <= 39) return 'assets/images/kingdoms/kingdom_fortress.png';
    return             'assets/images/kingdoms/kingdom_empire.png';
  }

  // Returns the kingdom stage name
  static String getStageName(int level) {
    if (level <= 4)  return 'Hovel';
    if (level <= 9)  return 'Village';
    if (level <= 14) return 'Town';
    if (level <= 19) return 'Keep';
    if (level <= 29) return 'Castle';
    if (level <= 39) return 'Fortress';
    return             'Empire';
  }

  // Returns levels remaining to next stage
  static int levelsToNextStage(int level) {
    if (level <= 4)  return 5 - level;
    if (level <= 9)  return 10 - level;
    if (level <= 14) return 15 - level;
    if (level <= 19) return 20 - level;
    if (level <= 29) return 30 - level;
    if (level <= 39) return 40 - level;
    return 0; // max stage
  }

  // Returns next stage name
  static String getNextStageName(int level) {
    if (level <= 4)  return 'Village';
    if (level <= 9)  return 'Town';
    if (level <= 14) return 'Keep';
    if (level <= 19) return 'Castle';
    if (level <= 29) return 'Fortress';
    if (level <= 39) return 'Empire';
    return 'MAX';
  }

  // Returns progress within current stage (0.0 to 1.0)
  static double getStageProgress(int level) {
    if (level <= 4)  return (level - 1) / 4.0;
    if (level <= 9)  return (level - 5) / 5.0;
    if (level <= 14) return (level - 10) / 5.0;
    if (level <= 19) return (level - 15) / 5.0;
    if (level <= 29) return (level - 20) / 10.0;
    if (level <= 39) return (level - 30) / 10.0;
    return 1.0;
  }

  // Returns unlock description for next stage
  static String getNextStageDescription(int level) {
    if (level <= 4)  
      return 'At level 5: A village emerges — houses, fences and a stone well.';
    if (level <= 9)  
      return 'At level 10: A bustling town — blacksmith, tavern, stone walls.';
    if (level <= 14) 
      return 'At level 15: A fortified keep — towers, gates and trained guards.';
    if (level <= 19) 
      return 'At level 20: A grand castle — moat, drawbridge and a royal court.';
    if (level <= 29) 
      return 'At level 30: A mighty fortress — cathedral, barracks and city walls.';
    if (level <= 39) 
      return 'At level 40: An empire rises — palace, districts and eternal glory.';
    return 'You have achieved the pinnacle of greatness, Your Majesty.';
  }
}
