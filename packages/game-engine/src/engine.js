// Headless duel engine (no DOM): the public API. Data (cards / heroes / quests / lodestar pools) is injected, so it runs in the
// browser, Node and the game server. The rules live in these parts:
//   state     constants, players, minions          turns    setup, mulligan, draw, turn flow
//   combat    damage, summons, deaths, winner      quests   job quests and job change
//   effects   one handler per card effect          actions  play / attack / power / Location / choices / Secrets
//   sl        the Grave Conductor (Echoes, Downbeat!, the shadow army)
//   kiln       the Glasswright (Lenses, Infinity, Purple) and the Infernal Chef (Fingers, Flambe, Burnt Tongue, Banquet)
//   queries   costs, targets, what is playable     clockwright Memory, Predict and the Clockwright cards
//   ai        opponent AI and look-ahead AUTO      forge    weapon refine        preview  what-if copies
//   save      a running match as JSON and back      lesson   the training hall's laid tables
export { GAME_RULES } from './rules.js';
export { UNSUPPORTED, runEffect } from './effects.js';
export { elementOf, jobCardId, buildJobCards, sameRef, heroPower, findMinion, spellBonus } from './state.js';
export { createGame, draw, nextFatigue, startTurn, endTurn, mulligan, mulliganable } from './turns.js';
export { bleedMinion, BLEED, dealDamage, heal, silenceMinion, resolveDeaths, summonN } from './combat.js';
export { trackQuest } from './quests.js';
export { ECHO_MAX, isConductor, enemyDied, musicReady } from './music.js';
export { DOMAIN_CARD, domainTax } from './domain.js';
export { LENS_MAX, SPICE_MAX, isGlasswright, isInfernalChef, isKiln, gainLenses, gainSpice, prismReady, flambeReady, kilnReady, banquetDamage, isDamageSpell } from './kiln.js';
export { effectiveCost, targetSpec, validTargets, attackTargets, canPlay, needsTarget } from './queries.js';
export { playCard, powerUsable, usePower, minionCanAttack, canHeroAttack, minionTargets, attack, activateLocation, locationTargetSpec, resolvePending, titanSkills, titanBound, titanReady, useTitan, isOutcast } from './actions.js';
export { MEMORY_MAX, isClockwright, memoryActive, memoryUpgradeActive, gainMemory, spendMemory, predict, aiPendingChoice } from './clockwright.js';
export { autoStep, aiStep, aiPlan, CLOCK_W, lookaheadChoose, clockwrightChoose, aiTurn, smartTurn } from './ai.js';
export { REFINE_RATES, refineProfile, doRefine, FORGE_COST, canRefine, canForge, forgeCard } from './forge.js';
export { lessonRef, lessonGame, lessonDo } from './lesson.js';
export { saveGame, loadGame } from './save.js';
export { previewCopy, previewLethal, previewAction, effectDamagePreview, liveNumbers } from './preview.js';
