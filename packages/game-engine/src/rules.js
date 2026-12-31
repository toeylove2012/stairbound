// Core pure Rules (Zero DOM dependencies)
export const GAME_RULES = {
  DECK_SIZE: 30,
  MAX_HAND: 10,
  MAX_BOARD: 7,
  MAX_MANA: 10,
  TURN_SECONDS: 60, // SSOT for turn fuse timer (web-client imports this)
  ARMOR_COUNTS_AS_DAMAGE_DEALT: true, // classic original rule
  TURN_TIMER_PAUSES_ON_GRAVEYARD: false, // User-locked rule
  PHASE2_HP_THRESHOLD: 0.5, // The Long Stair Overlord Boss triggers Phase 2 at <= 50% HP
  TOWER_FATIGUE_CAP: 3, // The Long Stair: an empty deck costs the climber at most this much per draw (boss fights last twice as long; without it, classes that draw a lot lose to their own deck)
  JOB_CARD_COST: 2, // Mana to play the job card earned from an Job Quest (game-balance value, not SKL data)
  GOLDEN_HERO_WINS: 25, // Hero Mastery: wins with a class to unlock its Golden Hero + Golden Hero Power (the only mastery reward)
  // Clockwright (Clockwright, Balanced Draft 2.1)
  MEMORY_MAX: 5, // Memory hard cap
  LENS_MAX: 3,          // Glasswright (the Glasswright): charges
  ECHO_MAX: 10,     // Grave Conductor (the Grave Conductor)
  SPICE_MAX: 5,    // Infernal Chef (the Infernal Chef)
  DOMAIN_TURNS: 2,          // a Domain lasts until the end of this many of its caster's next turns
  DOMAIN_BARRIER: { kaleido: 10, banquet: 12 },     // opened by its card. The Banquet needs no walls: it holds longer
  DOMAIN_POWER_BARRIER: { kaleido: 4, banquet: 7 }, // opened by the Hero Power, once per match
  DOMAIN_CHARGE: 5,         // spells cast before that Hero Power awakens
  FINAL_LOOP_BASE: 6, // Turn Back the Clock - Thirteenth Strike: 6 + 1 per Memory spent this game ...
  FINAL_LOOP_CAP: 16, // ... capped at 16 damage
  TOWER_RUN_COOLDOWN_DAYS: 7 // The Long Stair: one weekly run (climb until you lose), 7 days counted from the run's start
};

// The one element table (engine damage and every UI chart / badge read it): the key beats its value for +50% damage, at least +1.
export const ELEMENT_ADVANTAGE = {
  fire: 'wood', wood: 'wind', wind: 'earth', earth: 'lightning', lightning: 'water', water: 'fire', holy: 'shadow', shadow: 'holy'
};
