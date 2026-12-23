declare extern type handle with end
declare extern type agent extends handle with end
declare extern type event extends agent with end
declare extern type player extends agent with end
declare extern type widget extends agent with end
declare extern type unit extends widget with end
declare extern type destructable extends widget with end
declare extern type item extends widget with end
declare extern type ability extends agent with end
declare extern type buff extends ability with end
declare extern type force extends agent with end
declare extern type group extends agent with end
declare extern type trigger extends agent with end
declare extern type triggercondition extends agent with end
declare extern type triggeraction extends handle with end
declare extern type timer extends agent with end
declare extern type location extends agent with end
declare extern type region extends agent with end
declare extern type rect extends agent with end
declare extern type boolexpr extends agent with end
declare extern type sound extends agent with end
declare extern type conditionfunc extends boolexpr with end
declare extern type filterfunc extends boolexpr with end
declare extern type unitpool extends handle with end
declare extern type itempool extends handle with end
declare extern type race extends handle with end
declare extern type alliancetype extends handle with end
declare extern type racepreference extends handle with end
declare extern type gamestate extends handle with end
declare extern type igamestate extends gamestate with end
declare extern type fgamestate extends gamestate with end
declare extern type playerstate extends handle with end
declare extern type playerscore extends handle with end
declare extern type playergameresult extends handle with end
declare extern type unitstate extends handle with end
declare extern type aidifficulty extends handle with end
declare extern type eventid extends handle with end
declare extern type gameevent extends eventid with end
declare extern type playerevent extends eventid with end
declare extern type playerunitevent extends eventid with end
declare extern type unitevent extends eventid with end
declare extern type limitop extends eventid with end
declare extern type widgetevent extends eventid with end
declare extern type dialogevent extends eventid with end
declare extern type unittype extends handle with end
declare extern type gamespeed extends handle with end
declare extern type gamedifficulty extends handle with end
declare extern type gametype extends handle with end
declare extern type mapflag extends handle with end
declare extern type mapvisibility extends handle with end
declare extern type mapsetting extends handle with end
declare extern type mapdensity extends handle with end
declare extern type mapcontrol extends handle with end
declare extern type minimapicon extends handle with end
declare extern type playerslotstate extends handle with end
declare extern type volumegroup extends handle with end
declare extern type camerafield extends handle with end
declare extern type camerasetup extends handle with end
declare extern type playercolor extends handle with end
declare extern type placement extends handle with end
declare extern type startlocprio extends handle with end
declare extern type raritycontrol extends handle with end
declare extern type blendmode extends handle with end
declare extern type texmapflags extends handle with end
declare extern type effect extends agent with end
declare extern type effecttype extends handle with end
declare extern type weathereffect extends handle with end
declare extern type terraindeformation extends handle with end
declare extern type fogstate extends handle with end
declare extern type fogmodifier extends agent with end
declare extern type dialog extends agent with end
declare extern type button extends agent with end
declare extern type quest extends agent with end
declare extern type questitem extends agent with end
declare extern type defeatcondition extends agent with end
declare extern type timerdialog extends agent with end
declare extern type leaderboard extends agent with end
declare extern type multiboard extends agent with end
declare extern type multiboarditem extends agent with end
declare extern type trackable extends agent with end
declare extern type gamecache extends agent with end
declare extern type version extends handle with end
declare extern type itemtype extends handle with end
declare extern type texttag extends handle with end
declare extern type attacktype extends handle with end
declare extern type damagetype extends handle with end
declare extern type weapontype extends handle with end
declare extern type soundtype extends handle with end
declare extern type lightning extends handle with end
declare extern type pathingtype extends handle with end
declare extern type mousebuttontype extends handle with end
declare extern type animtype extends handle with end
declare extern type subanimtype extends handle with end
declare extern type image extends handle with end
declare extern type ubersplat extends handle with end
declare extern type hashtable extends agent with end
declare extern type framehandle extends agent with end
declare extern type originframetype extends handle with end
declare extern type framepointtype extends handle with end
declare extern type textaligntype extends handle with end
declare extern type frameeventtype extends handle with end
declare extern type oskeytype extends handle with end
declare extern type metakeytype extends handle with end
declare extern type abilityintegerfield extends handle with end
declare extern type abilityrealfield extends handle with end
declare extern type abilitybooleanfield extends handle with end
declare extern type abilitystringfield extends handle with end
declare extern type abilityintegerlevelfield extends handle with end
declare extern type abilityreallevelfield extends handle with end
declare extern type abilitybooleanlevelfield extends handle with end
declare extern type abilitystringlevelfield extends handle with end
declare extern type abilityintegerlevelarrayfield extends handle with end
declare extern type abilityreallevelarrayfield extends handle with end
declare extern type abilitybooleanlevelarrayfield extends handle with end
declare extern type abilitystringlevelarrayfield extends handle with end
declare extern type unitintegerfield extends handle with end
declare extern type unitrealfield extends handle with end
declare extern type unitbooleanfield extends handle with end
declare extern type unitstringfield extends handle with end
declare extern type unitweaponintegerfield extends handle with end
declare extern type unitweaponrealfield extends handle with end
declare extern type unitweaponbooleanfield extends handle with end
declare extern type unitweaponstringfield extends handle with end
declare extern type itemintegerfield extends handle with end
declare extern type itemrealfield extends handle with end
declare extern type itembooleanfield extends handle with end
declare extern type itemstringfield extends handle with end
declare extern type movetype extends handle with end
declare extern type targetflag extends handle with end
declare extern type armortype extends handle with end
declare extern type heroattribute extends handle with end
declare extern type defensetype extends handle with end
declare extern type regentype extends handle with end
declare extern type unitcategory extends handle with end
declare extern type pathingflag extends handle with end
declare extern type commandbuttoneffect extends handle with end
declare extern type fogstyle extends handle with end
declare extern type equipmentType extends handle with end
declare extern type itemTag extends handle with end
declare extern type loadoutslot extends handle with end
declare function FourCC(id: string): number
declare function ConvertRace(i: number): race
declare function ConvertAllianceType(i: number): alliancetype
declare function ConvertRacePref(i: number): racepreference
declare function ConvertIGameState(i: number): igamestate
declare function ConvertFGameState(i: number): fgamestate
declare function ConvertPlayerState(i: number): playerstate
declare function ConvertPlayerScore(i: number): playerscore
declare function ConvertPlayerGameResult(i: number): playergameresult
declare function ConvertUnitState(i: number): unitstate
declare function ConvertAIDifficulty(i: number): aidifficulty
declare function ConvertGameEvent(i: number): gameevent
declare function ConvertPlayerEvent(i: number): playerevent
declare function ConvertPlayerUnitEvent(i: number): playerunitevent
declare function ConvertWidgetEvent(i: number): widgetevent
declare function ConvertDialogEvent(i: number): dialogevent
declare function ConvertUnitEvent(i: number): unitevent
declare function ConvertLimitOp(i: number): limitop
declare function ConvertUnitType(i: number): unittype
declare function ConvertGameSpeed(i: number): gamespeed
declare function ConvertPlacement(i: number): placement
declare function ConvertStartLocPrio(i: number): startlocprio
declare function ConvertGameDifficulty(i: number): gamedifficulty
declare function ConvertGameType(i: number): gametype
declare function ConvertMapFlag(i: number): mapflag
declare function ConvertMapVisibility(i: number): mapvisibility
declare function ConvertMapSetting(i: number): mapsetting
declare function ConvertMapDensity(i: number): mapdensity
declare function ConvertMapControl(i: number): mapcontrol
declare function ConvertPlayerColor(i: number): playercolor
declare function ConvertPlayerSlotState(i: number): playerslotstate
declare function ConvertVolumeGroup(i: number): volumegroup
declare function ConvertCameraField(i: number): camerafield
declare function ConvertBlendMode(i: number): blendmode
declare function ConvertRarityControl(i: number): raritycontrol
declare function ConvertTexMapFlags(i: number): texmapflags
declare function ConvertFogState(i: number): fogstate
declare function ConvertEffectType(i: number): effecttype
declare function ConvertVersion(i: number): version
declare function ConvertItemType(i: number): itemtype
declare function ConvertAttackType(i: number): attacktype
declare function ConvertDamageType(i: number): damagetype
declare function ConvertWeaponType(i: number): weapontype
declare function ConvertSoundType(i: number): soundtype
declare function ConvertPathingType(i: number): pathingtype
declare function ConvertMouseButtonType(i: number): mousebuttontype
declare function ConvertAnimType(i: number): animtype
declare function ConvertSubAnimType(i: number): subanimtype
declare function ConvertOriginFrameType(i: number): originframetype
declare function ConvertFramePointType(i: number): framepointtype
declare function ConvertTextAlignType(i: number): textaligntype
declare function ConvertFrameEventType(i: number): frameeventtype
declare function ConvertOsKeyType(i: number): oskeytype
declare function ConvertAbilityIntegerField(i: number): abilityintegerfield
declare function ConvertAbilityRealField(i: number): abilityrealfield
declare function ConvertAbilityBooleanField(i: number): abilitybooleanfield
declare function ConvertAbilityStringField(i: number): abilitystringfield
declare function ConvertAbilityIntegerLevelField(i: number): abilityintegerlevelfield
declare function ConvertAbilityRealLevelField(i: number): abilityreallevelfield
declare function ConvertAbilityBooleanLevelField(i: number): abilitybooleanlevelfield
declare function ConvertAbilityStringLevelField(i: number): abilitystringlevelfield
declare function ConvertAbilityIntegerLevelArrayField(i: number): abilityintegerlevelarrayfield
declare function ConvertAbilityRealLevelArrayField(i: number): abilityreallevelarrayfield
declare function ConvertAbilityBooleanLevelArrayField(i: number): abilitybooleanlevelarrayfield
declare function ConvertAbilityStringLevelArrayField(i: number): abilitystringlevelarrayfield
declare function ConvertUnitIntegerField(i: number): unitintegerfield
declare function ConvertUnitRealField(i: number): unitrealfield
declare function ConvertUnitBooleanField(i: number): unitbooleanfield
declare function ConvertUnitStringField(i: number): unitstringfield
declare function ConvertUnitWeaponIntegerField(i: number): unitweaponintegerfield
declare function ConvertUnitWeaponRealField(i: number): unitweaponrealfield
declare function ConvertUnitWeaponBooleanField(i: number): unitweaponbooleanfield
declare function ConvertUnitWeaponStringField(i: number): unitweaponstringfield
declare function ConvertItemIntegerField(i: number): itemintegerfield
declare function ConvertItemRealField(i: number): itemrealfield
declare function ConvertItemBooleanField(i: number): itembooleanfield
declare function ConvertItemStringField(i: number): itemstringfield
declare function ConvertMoveType(i: number): movetype
declare function ConvertTargetFlag(i: number): targetflag
declare function ConvertArmorType(i: number): armortype
declare function ConvertHeroAttribute(i: number): heroattribute
declare function ConvertDefenseType(i: number): defensetype
declare function ConvertRegenType(i: number): regentype
declare function ConvertUnitCategory(i: number): unitcategory
declare function ConvertPathingFlag(i: number): pathingflag
declare function ConvertFogStyle(i: number): fogstyle
declare function ConvertEquipmentType(i: number): equipmentType
declare function ConvertItemTag(i: number): itemTag
declare function ConvertLoadoutSlot(i: number): loadoutslot
declare function OrderId(orderIdString: string): number
declare function OrderId2String(orderId: number): string
declare function UnitId(unitIdString: string): number
declare function UnitId2String(unitId: number): string
declare function AbilityId(abilityIdString: string): number
declare function AbilityId2String(abilityId: number): string
declare function GetObjectName(objectId: number): string
declare function GetBJMaxPlayers(): number
declare function GetBJPlayerNeutralVictim(): number
declare function GetBJPlayerNeutralExtra(): number
declare function GetBJMaxPlayerSlots(): number
declare function GetPlayerNeutralPassive(): number
declare function GetPlayerNeutralAggressive(): number
declare FALSE: boolean
declare TRUE: boolean
declare JASS_MAX_ARRAY_SIZE: number
declare PLAYER_NEUTRAL_PASSIVE: number
declare PLAYER_NEUTRAL_AGGRESSIVE: number
declare PLAYER_COLOR_RED: playercolor
declare PLAYER_COLOR_BLUE: playercolor
declare PLAYER_COLOR_CYAN: playercolor
declare PLAYER_COLOR_PURPLE: playercolor
declare PLAYER_COLOR_YELLOW: playercolor
declare PLAYER_COLOR_ORANGE: playercolor
declare PLAYER_COLOR_GREEN: playercolor
declare PLAYER_COLOR_PINK: playercolor
declare PLAYER_COLOR_LIGHT_GRAY: playercolor
declare PLAYER_COLOR_LIGHT_BLUE: playercolor
declare PLAYER_COLOR_AQUA: playercolor
declare PLAYER_COLOR_BROWN: playercolor
declare PLAYER_COLOR_MAROON: playercolor
declare PLAYER_COLOR_NAVY: playercolor
declare PLAYER_COLOR_TURQUOISE: playercolor
declare PLAYER_COLOR_VIOLET: playercolor
declare PLAYER_COLOR_WHEAT: playercolor
declare PLAYER_COLOR_PEACH: playercolor
declare PLAYER_COLOR_MINT: playercolor
declare PLAYER_COLOR_LAVENDER: playercolor
declare PLAYER_COLOR_COAL: playercolor
declare PLAYER_COLOR_SNOW: playercolor
declare PLAYER_COLOR_EMERALD: playercolor
declare PLAYER_COLOR_PEANUT: playercolor
declare PLAYER_COLOR_BLACK: playercolor
declare RACE_HUMAN: race
declare RACE_ORC: race
declare RACE_UNDEAD: race
declare RACE_NIGHTELF: race
declare RACE_DEMON: race
declare RACE_OTHER: race
declare PLAYER_GAME_RESULT_VICTORY: playergameresult
declare PLAYER_GAME_RESULT_DEFEAT: playergameresult
declare PLAYER_GAME_RESULT_TIE: playergameresult
declare PLAYER_GAME_RESULT_NEUTRAL: playergameresult
declare ALLIANCE_PASSIVE: alliancetype
declare ALLIANCE_HELP_REQUEST: alliancetype
declare ALLIANCE_HELP_RESPONSE: alliancetype
declare ALLIANCE_SHARED_XP: alliancetype
declare ALLIANCE_SHARED_SPELLS: alliancetype
declare ALLIANCE_SHARED_VISION: alliancetype
declare ALLIANCE_SHARED_CONTROL: alliancetype
declare ALLIANCE_SHARED_ADVANCED_CONTROL: alliancetype
declare ALLIANCE_RESCUABLE: alliancetype
declare ALLIANCE_SHARED_VISION_FORCED: alliancetype
declare VERSION_REIGN_OF_CHAOS: version
declare VERSION_FROZEN_THRONE: version
declare ATTACK_TYPE_NORMAL: attacktype
declare ATTACK_TYPE_MELEE: attacktype
declare ATTACK_TYPE_PIERCE: attacktype
declare ATTACK_TYPE_SIEGE: attacktype
declare ATTACK_TYPE_MAGIC: attacktype
declare ATTACK_TYPE_CHAOS: attacktype
declare ATTACK_TYPE_HERO: attacktype
declare DAMAGE_TYPE_UNKNOWN: damagetype
declare DAMAGE_TYPE_NORMAL: damagetype
declare DAMAGE_TYPE_ENHANCED: damagetype
declare DAMAGE_TYPE_FIRE: damagetype
declare DAMAGE_TYPE_COLD: damagetype
declare DAMAGE_TYPE_LIGHTNING: damagetype
declare DAMAGE_TYPE_POISON: damagetype
declare DAMAGE_TYPE_DISEASE: damagetype
declare DAMAGE_TYPE_DIVINE: damagetype
declare DAMAGE_TYPE_MAGIC: damagetype
declare DAMAGE_TYPE_SONIC: damagetype
declare DAMAGE_TYPE_ACID: damagetype
declare DAMAGE_TYPE_FORCE: damagetype
declare DAMAGE_TYPE_DEATH: damagetype
declare DAMAGE_TYPE_MIND: damagetype
declare DAMAGE_TYPE_PLANT: damagetype
declare DAMAGE_TYPE_DEFENSIVE: damagetype
declare DAMAGE_TYPE_DEMOLITION: damagetype
declare DAMAGE_TYPE_SLOW_POISON: damagetype
declare DAMAGE_TYPE_SPIRIT_LINK: damagetype
declare DAMAGE_TYPE_SHADOW_STRIKE: damagetype
declare DAMAGE_TYPE_UNIVERSAL: damagetype
declare WEAPON_TYPE_WHOKNOWS: weapontype
declare WEAPON_TYPE_METAL_LIGHT_CHOP: weapontype
declare WEAPON_TYPE_METAL_MEDIUM_CHOP: weapontype
declare WEAPON_TYPE_METAL_HEAVY_CHOP: weapontype
declare WEAPON_TYPE_METAL_LIGHT_SLICE: weapontype
declare WEAPON_TYPE_METAL_MEDIUM_SLICE: weapontype
declare WEAPON_TYPE_METAL_HEAVY_SLICE: weapontype
declare WEAPON_TYPE_METAL_MEDIUM_BASH: weapontype
declare WEAPON_TYPE_METAL_HEAVY_BASH: weapontype
declare WEAPON_TYPE_METAL_MEDIUM_STAB: weapontype
declare WEAPON_TYPE_METAL_HEAVY_STAB: weapontype
declare WEAPON_TYPE_WOOD_LIGHT_SLICE: weapontype
declare WEAPON_TYPE_WOOD_MEDIUM_SLICE: weapontype
declare WEAPON_TYPE_WOOD_HEAVY_SLICE: weapontype
declare WEAPON_TYPE_WOOD_LIGHT_BASH: weapontype
declare WEAPON_TYPE_WOOD_MEDIUM_BASH: weapontype
declare WEAPON_TYPE_WOOD_HEAVY_BASH: weapontype
declare WEAPON_TYPE_WOOD_LIGHT_STAB: weapontype
declare WEAPON_TYPE_WOOD_MEDIUM_STAB: weapontype
declare WEAPON_TYPE_CLAW_LIGHT_SLICE: weapontype
declare WEAPON_TYPE_CLAW_MEDIUM_SLICE: weapontype
declare WEAPON_TYPE_CLAW_HEAVY_SLICE: weapontype
declare WEAPON_TYPE_AXE_MEDIUM_CHOP: weapontype
declare WEAPON_TYPE_ROCK_HEAVY_BASH: weapontype
declare PATHING_TYPE_ANY: pathingtype
declare PATHING_TYPE_WALKABILITY: pathingtype
declare PATHING_TYPE_FLYABILITY: pathingtype
declare PATHING_TYPE_BUILDABILITY: pathingtype
declare PATHING_TYPE_PEONHARVESTPATHING: pathingtype
declare PATHING_TYPE_BLIGHTPATHING: pathingtype
declare PATHING_TYPE_FLOATABILITY: pathingtype
declare PATHING_TYPE_AMPHIBIOUSPATHING: pathingtype
declare MOUSE_BUTTON_TYPE_LEFT: mousebuttontype
declare MOUSE_BUTTON_TYPE_MIDDLE: mousebuttontype
declare MOUSE_BUTTON_TYPE_RIGHT: mousebuttontype
declare ANIM_TYPE_BIRTH: animtype
declare ANIM_TYPE_DEATH: animtype
declare ANIM_TYPE_DECAY: animtype
declare ANIM_TYPE_DISSIPATE: animtype
declare ANIM_TYPE_STAND: animtype
declare ANIM_TYPE_WALK: animtype
declare ANIM_TYPE_ATTACK: animtype
declare ANIM_TYPE_MORPH: animtype
declare ANIM_TYPE_SLEEP: animtype
declare ANIM_TYPE_SPELL: animtype
declare ANIM_TYPE_PORTRAIT: animtype
declare SUBANIM_TYPE_ROOTED: subanimtype
declare SUBANIM_TYPE_ALTERNATE_EX: subanimtype
declare SUBANIM_TYPE_LOOPING: subanimtype
declare SUBANIM_TYPE_SLAM: subanimtype
declare SUBANIM_TYPE_THROW: subanimtype
declare SUBANIM_TYPE_SPIKED: subanimtype
declare SUBANIM_TYPE_FAST: subanimtype
declare SUBANIM_TYPE_SPIN: subanimtype
declare SUBANIM_TYPE_READY: subanimtype
declare SUBANIM_TYPE_CHANNEL: subanimtype
declare SUBANIM_TYPE_DEFEND: subanimtype
declare SUBANIM_TYPE_VICTORY: subanimtype
declare SUBANIM_TYPE_TURN: subanimtype
declare SUBANIM_TYPE_LEFT: subanimtype
declare SUBANIM_TYPE_RIGHT: subanimtype
declare SUBANIM_TYPE_FIRE: subanimtype
declare SUBANIM_TYPE_FLESH: subanimtype
declare SUBANIM_TYPE_HIT: subanimtype
declare SUBANIM_TYPE_WOUNDED: subanimtype
declare SUBANIM_TYPE_LIGHT: subanimtype
declare SUBANIM_TYPE_MODERATE: subanimtype
declare SUBANIM_TYPE_SEVERE: subanimtype
declare SUBANIM_TYPE_CRITICAL: subanimtype
declare SUBANIM_TYPE_COMPLETE: subanimtype
declare SUBANIM_TYPE_GOLD: subanimtype
declare SUBANIM_TYPE_LUMBER: subanimtype
declare SUBANIM_TYPE_WORK: subanimtype
declare SUBANIM_TYPE_TALK: subanimtype
declare SUBANIM_TYPE_FIRST: subanimtype
declare SUBANIM_TYPE_SECOND: subanimtype
declare SUBANIM_TYPE_THIRD: subanimtype
declare SUBANIM_TYPE_FOURTH: subanimtype
declare SUBANIM_TYPE_FIFTH: subanimtype
declare SUBANIM_TYPE_ONE: subanimtype
declare SUBANIM_TYPE_TWO: subanimtype
declare SUBANIM_TYPE_THREE: subanimtype
declare SUBANIM_TYPE_FOUR: subanimtype
declare SUBANIM_TYPE_FIVE: subanimtype
declare SUBANIM_TYPE_SMALL: subanimtype
declare SUBANIM_TYPE_MEDIUM: subanimtype
declare SUBANIM_TYPE_LARGE: subanimtype
declare SUBANIM_TYPE_UPGRADE: subanimtype
declare SUBANIM_TYPE_DRAIN: subanimtype
declare SUBANIM_TYPE_FILL: subanimtype
declare SUBANIM_TYPE_CHAINLIGHTNING: subanimtype
declare SUBANIM_TYPE_EATTREE: subanimtype
declare SUBANIM_TYPE_PUKE: subanimtype
declare SUBANIM_TYPE_FLAIL: subanimtype
declare SUBANIM_TYPE_OFF: subanimtype
declare SUBANIM_TYPE_SWIM: subanimtype
declare SUBANIM_TYPE_ENTANGLE: subanimtype
declare SUBANIM_TYPE_BERSERK: subanimtype
declare RACE_PREF_HUMAN: racepreference
declare RACE_PREF_ORC: racepreference
declare RACE_PREF_NIGHTELF: racepreference
declare RACE_PREF_UNDEAD: racepreference
declare RACE_PREF_DEMON: racepreference
declare RACE_PREF_RANDOM: racepreference
declare RACE_PREF_USER_SELECTABLE: racepreference
declare RACE_PREF_FORSAKEN: racepreference
declare MAP_CONTROL_USER: mapcontrol
declare MAP_CONTROL_COMPUTER: mapcontrol
declare MAP_CONTROL_RESCUABLE: mapcontrol
declare MAP_CONTROL_NEUTRAL: mapcontrol
declare MAP_CONTROL_CREEP: mapcontrol
declare MAP_CONTROL_NONE: mapcontrol
declare GAME_TYPE_MELEE: gametype
declare GAME_TYPE_FFA: gametype
declare GAME_TYPE_USE_MAP_SETTINGS: gametype
declare GAME_TYPE_BLIZ: gametype
declare GAME_TYPE_ONE_ON_ONE: gametype
declare GAME_TYPE_TWO_TEAM_PLAY: gametype
declare GAME_TYPE_THREE_TEAM_PLAY: gametype
declare GAME_TYPE_FOUR_TEAM_PLAY: gametype
declare MAP_FOG_HIDE_TERRAIN: mapflag
declare MAP_FOG_MAP_EXPLORED: mapflag
declare MAP_FOG_ALWAYS_VISIBLE: mapflag
declare MAP_USE_HANDICAPS: mapflag
declare MAP_OBSERVERS: mapflag
declare MAP_OBSERVERS_ON_DEATH: mapflag
declare MAP_FIXED_COLORS: mapflag
declare MAP_LOCK_RESOURCE_TRADING: mapflag
declare MAP_RESOURCE_TRADING_ALLIES_ONLY: mapflag
declare MAP_LOCK_ALLIANCE_CHANGES: mapflag
declare MAP_ALLIANCE_CHANGES_HIDDEN: mapflag
declare MAP_CHEATS: mapflag
declare MAP_CHEATS_HIDDEN: mapflag
declare MAP_LOCK_SPEED: mapflag
declare MAP_LOCK_RANDOM_SEED: mapflag
declare MAP_SHARED_ADVANCED_CONTROL: mapflag
declare MAP_RANDOM_HERO: mapflag
declare MAP_RANDOM_RACES: mapflag
declare MAP_RELOADED: mapflag
declare MAP_PLACEMENT_RANDOM: placement
declare MAP_PLACEMENT_FIXED: placement
declare MAP_PLACEMENT_USE_MAP_SETTINGS: placement
declare MAP_PLACEMENT_TEAMS_TOGETHER: placement
declare MAP_LOC_PRIO_LOW: startlocprio
declare MAP_LOC_PRIO_HIGH: startlocprio
declare MAP_LOC_PRIO_NOT: startlocprio
declare MAP_DENSITY_NONE: mapdensity
declare MAP_DENSITY_LIGHT: mapdensity
declare MAP_DENSITY_MEDIUM: mapdensity
declare MAP_DENSITY_HEAVY: mapdensity
declare MAP_DIFFICULTY_EASY: gamedifficulty
declare MAP_DIFFICULTY_NORMAL: gamedifficulty
declare MAP_DIFFICULTY_HARD: gamedifficulty
declare MAP_DIFFICULTY_INSANE: gamedifficulty
declare MAP_SPEED_SLOWEST: gamespeed
declare MAP_SPEED_SLOW: gamespeed
declare MAP_SPEED_NORMAL: gamespeed
declare MAP_SPEED_FAST: gamespeed
declare MAP_SPEED_FASTEST: gamespeed
declare PLAYER_SLOT_STATE_EMPTY: playerslotstate
declare PLAYER_SLOT_STATE_PLAYING: playerslotstate
declare PLAYER_SLOT_STATE_LEFT: playerslotstate
declare FOG_STYLE_LINEAR: fogstyle
declare FOG_STYLE_EXP: fogstyle
declare FOG_STYLE_EXP2: fogstyle
declare FOG_STYLE_HEIGHT: fogstyle
declare FOG_STYLE_NEW_EXP: fogstyle
declare FOG_STYLE_NEW_EXP_2: fogstyle
declare SOUND_VOLUMEGROUP_UNITMOVEMENT: volumegroup
declare SOUND_VOLUMEGROUP_UNITSOUNDS: volumegroup
declare SOUND_VOLUMEGROUP_COMBAT: volumegroup
declare SOUND_VOLUMEGROUP_SPELLS: volumegroup
declare SOUND_VOLUMEGROUP_UI: volumegroup
declare SOUND_VOLUMEGROUP_MUSIC: volumegroup
declare SOUND_VOLUMEGROUP_AMBIENTSOUNDS: volumegroup
declare SOUND_VOLUMEGROUP_FIRE: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_GENERAL: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_AMBIENT: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_MUSIC: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_DIALOGUE: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_SOUND_EFFECTS_1: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_SOUND_EFFECTS_2: volumegroup
declare SOUND_VOLUMEGROUP_CINEMATIC_SOUND_EFFECTS_3: volumegroup
declare GAME_STATE_DIVINE_INTERVENTION: igamestate
declare GAME_STATE_DISCONNECTED: igamestate
declare GAME_STATE_TIME_OF_DAY: fgamestate
declare PLAYER_STATE_GAME_RESULT: playerstate
declare PLAYER_STATE_RESOURCE_GOLD: playerstate
declare PLAYER_STATE_RESOURCE_LUMBER: playerstate
declare PLAYER_STATE_RESOURCE_HERO_TOKENS: playerstate
declare PLAYER_STATE_RESOURCE_FOOD_CAP: playerstate
declare PLAYER_STATE_RESOURCE_FOOD_USED: playerstate
declare PLAYER_STATE_FOOD_CAP_CEILING: playerstate
declare PLAYER_STATE_GIVES_BOUNTY: playerstate
declare PLAYER_STATE_ALLIED_VICTORY: playerstate
declare PLAYER_STATE_PLACED: playerstate
declare PLAYER_STATE_OBSERVER_ON_DEATH: playerstate
declare PLAYER_STATE_OBSERVER: playerstate
declare PLAYER_STATE_UNFOLLOWABLE: playerstate
declare PLAYER_STATE_GOLD_UPKEEP_RATE: playerstate
declare PLAYER_STATE_LUMBER_UPKEEP_RATE: playerstate
declare PLAYER_STATE_GOLD_GATHERED: playerstate
declare PLAYER_STATE_LUMBER_GATHERED: playerstate
declare PLAYER_STATE_NO_CREEP_SLEEP: playerstate
declare UNIT_STATE_LIFE: unitstate
declare UNIT_STATE_MAX_LIFE: unitstate
declare UNIT_STATE_MANA: unitstate
declare UNIT_STATE_MAX_MANA: unitstate
declare AI_DIFFICULTY_NEWBIE: aidifficulty
declare AI_DIFFICULTY_NORMAL: aidifficulty
declare AI_DIFFICULTY_INSANE: aidifficulty
declare PLAYER_SCORE_UNITS_TRAINED: playerscore
declare PLAYER_SCORE_UNITS_KILLED: playerscore
declare PLAYER_SCORE_STRUCT_BUILT: playerscore
declare PLAYER_SCORE_STRUCT_RAZED: playerscore
declare PLAYER_SCORE_TECH_PERCENT: playerscore
declare PLAYER_SCORE_FOOD_MAXPROD: playerscore
declare PLAYER_SCORE_FOOD_MAXUSED: playerscore
declare PLAYER_SCORE_HEROES_KILLED: playerscore
declare PLAYER_SCORE_ITEMS_GAINED: playerscore
declare PLAYER_SCORE_MERCS_HIRED: playerscore
declare PLAYER_SCORE_GOLD_MINED_TOTAL: playerscore
declare PLAYER_SCORE_GOLD_MINED_UPKEEP: playerscore
declare PLAYER_SCORE_GOLD_LOST_UPKEEP: playerscore
declare PLAYER_SCORE_GOLD_LOST_TAX: playerscore
declare PLAYER_SCORE_GOLD_GIVEN: playerscore
declare PLAYER_SCORE_GOLD_RECEIVED: playerscore
declare PLAYER_SCORE_LUMBER_TOTAL: playerscore
declare PLAYER_SCORE_LUMBER_LOST_UPKEEP: playerscore
declare PLAYER_SCORE_LUMBER_LOST_TAX: playerscore
declare PLAYER_SCORE_LUMBER_GIVEN: playerscore
declare PLAYER_SCORE_LUMBER_RECEIVED: playerscore
declare PLAYER_SCORE_UNIT_TOTAL: playerscore
declare PLAYER_SCORE_HERO_TOTAL: playerscore
declare PLAYER_SCORE_RESOURCE_TOTAL: playerscore
declare PLAYER_SCORE_TOTAL: playerscore
declare EVENT_GAME_VICTORY: gameevent
declare EVENT_GAME_END_LEVEL: gameevent
declare EVENT_GAME_VARIABLE_LIMIT: gameevent
declare EVENT_GAME_STATE_LIMIT: gameevent
declare EVENT_GAME_TIMER_EXPIRED: gameevent
declare EVENT_GAME_ENTER_REGION: gameevent
declare EVENT_GAME_LEAVE_REGION: gameevent
declare EVENT_GAME_TRACKABLE_HIT: gameevent
declare EVENT_GAME_TRACKABLE_TRACK: gameevent
declare EVENT_GAME_SHOW_SKILL: gameevent
declare EVENT_GAME_BUILD_SUBMENU: gameevent
declare EVENT_PLAYER_STATE_LIMIT: playerevent
declare EVENT_PLAYER_ALLIANCE_CHANGED: playerevent
declare EVENT_PLAYER_DEFEAT: playerevent
declare EVENT_PLAYER_VICTORY: playerevent
declare EVENT_PLAYER_LEAVE: playerevent
declare EVENT_PLAYER_CHAT: playerevent
declare EVENT_PLAYER_END_CINEMATIC: playerevent
declare EVENT_PLAYER_UNIT_ATTACKED: playerunitevent
declare EVENT_PLAYER_UNIT_RESCUED: playerunitevent
declare EVENT_PLAYER_UNIT_DEATH: playerunitevent
declare EVENT_PLAYER_UNIT_DECAY: playerunitevent
declare EVENT_PLAYER_UNIT_DETECTED: playerunitevent
declare EVENT_PLAYER_UNIT_HIDDEN: playerunitevent
declare EVENT_PLAYER_UNIT_SELECTED: playerunitevent
declare EVENT_PLAYER_UNIT_DESELECTED: playerunitevent
declare EVENT_PLAYER_UNIT_CONSTRUCT_START: playerunitevent
declare EVENT_PLAYER_UNIT_CONSTRUCT_CANCEL: playerunitevent
declare EVENT_PLAYER_UNIT_CONSTRUCT_FINISH: playerunitevent
declare EVENT_PLAYER_UNIT_UPGRADE_START: playerunitevent
declare EVENT_PLAYER_UNIT_UPGRADE_CANCEL: playerunitevent
declare EVENT_PLAYER_UNIT_UPGRADE_FINISH: playerunitevent
declare EVENT_PLAYER_UNIT_TRAIN_START: playerunitevent
declare EVENT_PLAYER_UNIT_TRAIN_CANCEL: playerunitevent
declare EVENT_PLAYER_UNIT_TRAIN_FINISH: playerunitevent
declare EVENT_PLAYER_UNIT_RESEARCH_START: playerunitevent
declare EVENT_PLAYER_UNIT_RESEARCH_CANCEL: playerunitevent
declare EVENT_PLAYER_UNIT_RESEARCH_FINISH: playerunitevent
declare EVENT_PLAYER_UNIT_ISSUED_ORDER: playerunitevent
declare EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER: playerunitevent
declare EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER: playerunitevent
declare EVENT_PLAYER_UNIT_ISSUED_UNIT_ORDER: playerunitevent
declare EVENT_PLAYER_HERO_LEVEL: playerunitevent
declare EVENT_PLAYER_HERO_SKILL: playerunitevent
declare EVENT_PLAYER_HERO_REVIVABLE: playerunitevent
declare EVENT_PLAYER_HERO_REVIVE_START: playerunitevent
declare EVENT_PLAYER_HERO_REVIVE_CANCEL: playerunitevent
declare EVENT_PLAYER_HERO_REVIVE_FINISH: playerunitevent
declare EVENT_PLAYER_UNIT_SUMMON: playerunitevent
declare EVENT_PLAYER_UNIT_DROP_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_PICKUP_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_USE_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_LOADED: playerunitevent
declare EVENT_PLAYER_UNIT_DAMAGED: playerunitevent
declare EVENT_PLAYER_UNIT_DAMAGING: playerunitevent
declare EVENT_UNIT_DAMAGED: unitevent
declare EVENT_UNIT_DAMAGING: unitevent
declare EVENT_UNIT_DEATH: unitevent
declare EVENT_UNIT_DECAY: unitevent
declare EVENT_UNIT_DETECTED: unitevent
declare EVENT_UNIT_HIDDEN: unitevent
declare EVENT_UNIT_SELECTED: unitevent
declare EVENT_UNIT_DESELECTED: unitevent
declare EVENT_UNIT_STATE_LIMIT: unitevent
declare EVENT_UNIT_ACQUIRED_TARGET: unitevent
declare EVENT_UNIT_TARGET_IN_RANGE: unitevent
declare EVENT_UNIT_ATTACKED: unitevent
declare EVENT_UNIT_RESCUED: unitevent
declare EVENT_UNIT_CONSTRUCT_CANCEL: unitevent
declare EVENT_UNIT_CONSTRUCT_FINISH: unitevent
declare EVENT_UNIT_UPGRADE_START: unitevent
declare EVENT_UNIT_UPGRADE_CANCEL: unitevent
declare EVENT_UNIT_UPGRADE_FINISH: unitevent
declare EVENT_UNIT_TRAIN_START: unitevent
declare EVENT_UNIT_TRAIN_CANCEL: unitevent
declare EVENT_UNIT_TRAIN_FINISH: unitevent
declare EVENT_UNIT_RESEARCH_START: unitevent
declare EVENT_UNIT_RESEARCH_CANCEL: unitevent
declare EVENT_UNIT_RESEARCH_FINISH: unitevent
declare EVENT_UNIT_ISSUED_ORDER: unitevent
declare EVENT_UNIT_ISSUED_POINT_ORDER: unitevent
declare EVENT_UNIT_ISSUED_TARGET_ORDER: unitevent
declare EVENT_UNIT_HERO_LEVEL: unitevent
declare EVENT_UNIT_HERO_SKILL: unitevent
declare EVENT_UNIT_HERO_REVIVABLE: unitevent
declare EVENT_UNIT_HERO_REVIVE_START: unitevent
declare EVENT_UNIT_HERO_REVIVE_CANCEL: unitevent
declare EVENT_UNIT_HERO_REVIVE_FINISH: unitevent
declare EVENT_UNIT_SUMMON: unitevent
declare EVENT_UNIT_DROP_ITEM: unitevent
declare EVENT_UNIT_PICKUP_ITEM: unitevent
declare EVENT_UNIT_USE_ITEM: unitevent
declare EVENT_UNIT_LOADED: unitevent
declare EVENT_WIDGET_DEATH: widgetevent
declare EVENT_DIALOG_BUTTON_CLICK: dialogevent
declare EVENT_DIALOG_CLICK: dialogevent
declare EVENT_GAME_LOADED: gameevent
declare EVENT_GAME_TOURNAMENT_FINISH_SOON: gameevent
declare EVENT_GAME_TOURNAMENT_FINISH_NOW: gameevent
declare EVENT_GAME_SAVE: gameevent
declare EVENT_GAME_CUSTOM_UI_FRAME: gameevent
declare EVENT_PLAYER_ARROW_LEFT_DOWN: playerevent
declare EVENT_PLAYER_ARROW_LEFT_UP: playerevent
declare EVENT_PLAYER_ARROW_RIGHT_DOWN: playerevent
declare EVENT_PLAYER_ARROW_RIGHT_UP: playerevent
declare EVENT_PLAYER_ARROW_DOWN_DOWN: playerevent
declare EVENT_PLAYER_ARROW_DOWN_UP: playerevent
declare EVENT_PLAYER_ARROW_UP_DOWN: playerevent
declare EVENT_PLAYER_ARROW_UP_UP: playerevent
declare EVENT_PLAYER_MOUSE_DOWN: playerevent
declare EVENT_PLAYER_MOUSE_UP: playerevent
declare EVENT_PLAYER_MOUSE_MOVE: playerevent
declare EVENT_PLAYER_SYNC_DATA: playerevent
declare EVENT_PLAYER_KEY: playerevent
declare EVENT_PLAYER_KEY_DOWN: playerevent
declare EVENT_PLAYER_KEY_UP: playerevent
declare EVENT_PLAYER_UNIT_SELL: playerunitevent
declare EVENT_PLAYER_UNIT_CHANGE_OWNER: playerunitevent
declare EVENT_PLAYER_UNIT_SELL_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_SPELL_CHANNEL: playerunitevent
declare EVENT_PLAYER_UNIT_SPELL_CAST: playerunitevent
declare EVENT_PLAYER_UNIT_SPELL_EFFECT: playerunitevent
declare EVENT_PLAYER_UNIT_SPELL_FINISH: playerunitevent
declare EVENT_PLAYER_UNIT_SPELL_ENDCAST: playerunitevent
declare EVENT_PLAYER_UNIT_PAWN_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_STACK_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_EQUIP_ITEM: playerunitevent
declare EVENT_PLAYER_UNIT_UNEQUIP_ITEM: playerunitevent
declare EVENT_UNIT_SELL: unitevent
declare EVENT_UNIT_CHANGE_OWNER: unitevent
declare EVENT_UNIT_SELL_ITEM: unitevent
declare EVENT_UNIT_SPELL_CHANNEL: unitevent
declare EVENT_UNIT_SPELL_CAST: unitevent
declare EVENT_UNIT_SPELL_EFFECT: unitevent
declare EVENT_UNIT_SPELL_FINISH: unitevent
declare EVENT_UNIT_SPELL_ENDCAST: unitevent
declare EVENT_UNIT_PAWN_ITEM: unitevent
declare EVENT_UNIT_STACK_ITEM: unitevent
declare EVENT_UNIT_EQUIP_ITEM: unitevent
declare EVENT_UNIT_UNEQUIP_ITEM: unitevent
declare LESS_THAN: limitop
declare LESS_THAN_OR_EQUAL: limitop
declare EQUAL: limitop
declare GREATER_THAN_OR_EQUAL: limitop
declare GREATER_THAN: limitop
declare NOT_EQUAL: limitop
declare UNIT_TYPE_HERO: unittype
declare UNIT_TYPE_DEAD: unittype
declare UNIT_TYPE_STRUCTURE: unittype
declare UNIT_TYPE_FLYING: unittype
declare UNIT_TYPE_GROUND: unittype
declare UNIT_TYPE_ATTACKS_FLYING: unittype
declare UNIT_TYPE_ATTACKS_GROUND: unittype
declare UNIT_TYPE_MELEE_ATTACKER: unittype
declare UNIT_TYPE_RANGED_ATTACKER: unittype
declare UNIT_TYPE_GIANT: unittype
declare UNIT_TYPE_SUMMONED: unittype
declare UNIT_TYPE_STUNNED: unittype
declare UNIT_TYPE_PLAGUED: unittype
declare UNIT_TYPE_SNARED: unittype
declare UNIT_TYPE_UNDEAD: unittype
declare UNIT_TYPE_MECHANICAL: unittype
declare UNIT_TYPE_PEON: unittype
declare UNIT_TYPE_SAPPER: unittype
declare UNIT_TYPE_TOWNHALL: unittype
declare UNIT_TYPE_ANCIENT: unittype
declare UNIT_TYPE_TAUREN: unittype
declare UNIT_TYPE_POISONED: unittype
declare UNIT_TYPE_POLYMORPHED: unittype
declare UNIT_TYPE_SLEEPING: unittype
declare UNIT_TYPE_RESISTANT: unittype
declare UNIT_TYPE_ETHEREAL: unittype
declare UNIT_TYPE_MAGIC_IMMUNE: unittype
declare ITEM_TYPE_PERMANENT: itemtype
declare ITEM_TYPE_CHARGED: itemtype
declare ITEM_TYPE_POWERUP: itemtype
declare ITEM_TYPE_ARTIFACT: itemtype
declare ITEM_TYPE_PURCHASABLE: itemtype
declare ITEM_TYPE_CAMPAIGN: itemtype
declare ITEM_TYPE_MISCELLANEOUS: itemtype
declare ITEM_TYPE_EQUIPMENT: itemtype
declare ITEM_TYPE_UNKNOWN: itemtype
declare ITEM_TYPE_ANY: itemtype
declare ITEM_TYPE_TOME: itemtype
declare EQUIPMENT_TYPE_NONE: equipmentType
declare EQUIPMENT_TYPE_HEAD: equipmentType
declare EQUIPMENT_TYPE_CHEST: equipmentType
declare EQUIPMENT_TYPE_GLOVES: equipmentType
declare EQUIPMENT_TYPE_BOOTS: equipmentType
declare EQUIPMENT_TYPE_RING: equipmentType
declare EQUIPMENT_TYPE_PRIMARY: equipmentType
declare EQUIPMENT_TYPE_OFFHAND: equipmentType
declare EQUIPMENT_TYPE_TRINKET: equipmentType
declare EQUIPMENT_TYPE_ANY: equipmentType
declare ITEMTAG_TYPE_UNDEFINED: itemTag
declare ITEMTAG_TYPE_DROPPABLE: itemTag
declare ITEMTAG_TYPE_QUESTREWARD: itemTag
declare ITEMTAG_TYPE_BOSSDROP: itemTag
declare ITEMTAG_TYPE_SECRET: itemTag
declare ITEMTAG_TYPE_PUZZLE: itemTag
declare ITEMTAG_TYPE_WORLD: itemTag
declare ITEMTAG_TYPE_SHOP: itemTag
declare ITEMTAG_TYPE_ANY: itemTag
declare EQUIPMENT_LOADOUT_SLOT_HEAD: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_CHEST: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_GLOVES: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_BOOTS: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_RING: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_RINGALT: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_PRIMARY: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_OFFHAND: loadoutslot
declare EQUIPMENT_LOADOUT_SLOT_TRINKET: loadoutslot
declare CAMERA_FIELD_TARGET_DISTANCE: camerafield
declare CAMERA_FIELD_FARZ: camerafield
declare CAMERA_FIELD_ANGLE_OF_ATTACK: camerafield
declare CAMERA_FIELD_FIELD_OF_VIEW: camerafield
declare CAMERA_FIELD_ROLL: camerafield
declare CAMERA_FIELD_ROTATION: camerafield
declare CAMERA_FIELD_ZOFFSET: camerafield
declare CAMERA_FIELD_NEARZ: camerafield
declare CAMERA_FIELD_LOCAL_PITCH: camerafield
declare CAMERA_FIELD_LOCAL_YAW: camerafield
declare CAMERA_FIELD_LOCAL_ROLL: camerafield
declare CAMERA_FIELD_DEPTH_OF_FIELD_DISTANCE: camerafield
declare CAMERA_FIELD_DEPTH_OF_FIELD_SCALE: camerafield
declare CAMERA_FIELD_ZABSOLUTE: camerafield
declare BLEND_MODE_NONE: blendmode
declare BLEND_MODE_DONT_CARE: blendmode
declare BLEND_MODE_KEYALPHA: blendmode
declare BLEND_MODE_BLEND: blendmode
declare BLEND_MODE_ADDITIVE: blendmode
declare BLEND_MODE_MODULATE: blendmode
declare BLEND_MODE_MODULATE_2X: blendmode
declare RARITY_FREQUENT: raritycontrol
declare RARITY_RARE: raritycontrol
declare TEXMAP_FLAG_NONE: texmapflags
declare TEXMAP_FLAG_WRAP_U: texmapflags
declare TEXMAP_FLAG_WRAP_V: texmapflags
declare TEXMAP_FLAG_WRAP_UV: texmapflags
declare FOG_OF_WAR_MASKED: fogstate
declare FOG_OF_WAR_FOGGED: fogstate
declare FOG_OF_WAR_VISIBLE: fogstate
declare CAMERA_MARGIN_LEFT: number
declare CAMERA_MARGIN_RIGHT: number
declare CAMERA_MARGIN_TOP: number
declare CAMERA_MARGIN_BOTTOM: number
declare EFFECT_TYPE_EFFECT: effecttype
declare EFFECT_TYPE_TARGET: effecttype
declare EFFECT_TYPE_CASTER: effecttype
declare EFFECT_TYPE_SPECIAL: effecttype
declare EFFECT_TYPE_AREA_EFFECT: effecttype
declare EFFECT_TYPE_MISSILE: effecttype
declare EFFECT_TYPE_LIGHTNING: effecttype
declare SOUND_TYPE_EFFECT: soundtype
declare SOUND_TYPE_EFFECT_LOOPED: soundtype
declare ORIGIN_FRAME_GAME_UI: originframetype
declare ORIGIN_FRAME_COMMAND_BUTTON: originframetype
declare ORIGIN_FRAME_HERO_BAR: originframetype
declare ORIGIN_FRAME_HERO_BUTTON: originframetype
declare ORIGIN_FRAME_HERO_HP_BAR: originframetype
declare ORIGIN_FRAME_HERO_MANA_BAR: originframetype
declare ORIGIN_FRAME_HERO_BUTTON_INDICATOR: originframetype
declare ORIGIN_FRAME_ITEM_BUTTON: originframetype
declare ORIGIN_FRAME_MINIMAP: originframetype
declare ORIGIN_FRAME_MINIMAP_BUTTON: originframetype
declare ORIGIN_FRAME_SYSTEM_BUTTON: originframetype
declare ORIGIN_FRAME_TOOLTIP: originframetype
declare ORIGIN_FRAME_UBERTOOLTIP: originframetype
declare ORIGIN_FRAME_CHAT_MSG: originframetype
declare ORIGIN_FRAME_UNIT_MSG: originframetype
declare ORIGIN_FRAME_TOP_MSG: originframetype
declare ORIGIN_FRAME_PORTRAIT: originframetype
declare ORIGIN_FRAME_WORLD_FRAME: originframetype
declare ORIGIN_FRAME_SIMPLE_UI_PARENT: originframetype
declare ORIGIN_FRAME_PORTRAIT_HP_TEXT: originframetype
declare ORIGIN_FRAME_PORTRAIT_MANA_TEXT: originframetype
declare ORIGIN_FRAME_UNIT_PANEL_BUFF_BAR: originframetype
declare ORIGIN_FRAME_UNIT_PANEL_BUFF_BAR_LABEL: originframetype
declare FRAMEPOINT_TOPLEFT: framepointtype
declare FRAMEPOINT_TOP: framepointtype
declare FRAMEPOINT_TOPRIGHT: framepointtype
declare FRAMEPOINT_LEFT: framepointtype
declare FRAMEPOINT_CENTER: framepointtype
declare FRAMEPOINT_RIGHT: framepointtype
declare FRAMEPOINT_BOTTOMLEFT: framepointtype
declare FRAMEPOINT_BOTTOM: framepointtype
declare FRAMEPOINT_BOTTOMRIGHT: framepointtype
declare TEXT_JUSTIFY_TOP: textaligntype
declare TEXT_JUSTIFY_MIDDLE: textaligntype
declare TEXT_JUSTIFY_BOTTOM: textaligntype
declare TEXT_JUSTIFY_LEFT: textaligntype
declare TEXT_JUSTIFY_CENTER: textaligntype
declare TEXT_JUSTIFY_RIGHT: textaligntype
declare FRAMEEVENT_CONTROL_CLICK: frameeventtype
declare FRAMEEVENT_MOUSE_ENTER: frameeventtype
declare FRAMEEVENT_MOUSE_LEAVE: frameeventtype
declare FRAMEEVENT_MOUSE_UP: frameeventtype
declare FRAMEEVENT_MOUSE_DOWN: frameeventtype
declare FRAMEEVENT_MOUSE_WHEEL: frameeventtype
declare FRAMEEVENT_CHECKBOX_CHECKED: frameeventtype
declare FRAMEEVENT_CHECKBOX_UNCHECKED: frameeventtype
declare FRAMEEVENT_EDITBOX_TEXT_CHANGED: frameeventtype
declare FRAMEEVENT_POPUPMENU_ITEM_CHANGED: frameeventtype
declare FRAMEEVENT_MOUSE_DOUBLECLICK: frameeventtype
declare FRAMEEVENT_SPRITE_ANIM_UPDATE: frameeventtype
declare FRAMEEVENT_SLIDER_VALUE_CHANGED: frameeventtype
declare FRAMEEVENT_DIALOG_CANCEL: frameeventtype
declare FRAMEEVENT_DIALOG_ACCEPT: frameeventtype
declare FRAMEEVENT_EDITBOX_ENTER: frameeventtype
declare OSKEY_BACKSPACE: oskeytype
declare OSKEY_TAB: oskeytype
declare OSKEY_CLEAR: oskeytype
declare OSKEY_RETURN: oskeytype
declare OSKEY_SHIFT: oskeytype
declare OSKEY_CONTROL: oskeytype
declare OSKEY_ALT: oskeytype
declare OSKEY_PAUSE: oskeytype
declare OSKEY_CAPSLOCK: oskeytype
declare OSKEY_KANA: oskeytype
declare OSKEY_HANGUL: oskeytype
declare OSKEY_JUNJA: oskeytype
declare OSKEY_FINAL: oskeytype
declare OSKEY_HANJA: oskeytype
declare OSKEY_KANJI: oskeytype
declare OSKEY_ESCAPE: oskeytype
declare OSKEY_CONVERT: oskeytype
declare OSKEY_NONCONVERT: oskeytype
declare OSKEY_ACCEPT: oskeytype
declare OSKEY_MODECHANGE: oskeytype
declare OSKEY_SPACE: oskeytype
declare OSKEY_PAGEUP: oskeytype
declare OSKEY_PAGEDOWN: oskeytype
declare OSKEY_END: oskeytype
declare OSKEY_HOME: oskeytype
declare OSKEY_LEFT: oskeytype
declare OSKEY_UP: oskeytype
declare OSKEY_RIGHT: oskeytype
declare OSKEY_DOWN: oskeytype
declare OSKEY_SELECT: oskeytype
declare OSKEY_PRINT: oskeytype
declare OSKEY_EXECUTE: oskeytype
declare OSKEY_PRINTSCREEN: oskeytype
declare OSKEY_INSERT: oskeytype
declare OSKEY_DELETE: oskeytype
declare OSKEY_HELP: oskeytype
declare OSKEY_0: oskeytype
declare OSKEY_1: oskeytype
declare OSKEY_2: oskeytype
declare OSKEY_3: oskeytype
declare OSKEY_4: oskeytype
declare OSKEY_5: oskeytype
declare OSKEY_6: oskeytype
declare OSKEY_7: oskeytype
declare OSKEY_8: oskeytype
declare OSKEY_9: oskeytype
declare OSKEY_A: oskeytype
declare OSKEY_B: oskeytype
declare OSKEY_C: oskeytype
declare OSKEY_D: oskeytype
declare OSKEY_E: oskeytype
declare OSKEY_F: oskeytype
declare OSKEY_G: oskeytype
declare OSKEY_H: oskeytype
declare OSKEY_I: oskeytype
declare OSKEY_J: oskeytype
declare OSKEY_K: oskeytype
declare OSKEY_L: oskeytype
declare OSKEY_M: oskeytype
declare OSKEY_N: oskeytype
declare OSKEY_O: oskeytype
declare OSKEY_P: oskeytype
declare OSKEY_Q: oskeytype
declare OSKEY_R: oskeytype
declare OSKEY_S: oskeytype
declare OSKEY_T: oskeytype
declare OSKEY_U: oskeytype
declare OSKEY_V: oskeytype
declare OSKEY_W: oskeytype
declare OSKEY_X: oskeytype
declare OSKEY_Y: oskeytype
declare OSKEY_Z: oskeytype
declare OSKEY_LMETA: oskeytype
declare OSKEY_RMETA: oskeytype
declare OSKEY_APPS: oskeytype
declare OSKEY_SLEEP: oskeytype
declare OSKEY_NUMPAD0: oskeytype
declare OSKEY_NUMPAD1: oskeytype
declare OSKEY_NUMPAD2: oskeytype
declare OSKEY_NUMPAD3: oskeytype
declare OSKEY_NUMPAD4: oskeytype
declare OSKEY_NUMPAD5: oskeytype
declare OSKEY_NUMPAD6: oskeytype
declare OSKEY_NUMPAD7: oskeytype
declare OSKEY_NUMPAD8: oskeytype
declare OSKEY_NUMPAD9: oskeytype
declare OSKEY_MULTIPLY: oskeytype
declare OSKEY_ADD: oskeytype
declare OSKEY_SEPARATOR: oskeytype
declare OSKEY_SUBTRACT: oskeytype
declare OSKEY_DECIMAL: oskeytype
declare OSKEY_DIVIDE: oskeytype
declare OSKEY_F1: oskeytype
declare OSKEY_F2: oskeytype
declare OSKEY_F3: oskeytype
declare OSKEY_F4: oskeytype
declare OSKEY_F5: oskeytype
declare OSKEY_F6: oskeytype
declare OSKEY_F7: oskeytype
declare OSKEY_F8: oskeytype
declare OSKEY_F9: oskeytype
declare OSKEY_F10: oskeytype
declare OSKEY_F11: oskeytype
declare OSKEY_F12: oskeytype
declare OSKEY_F13: oskeytype
declare OSKEY_F14: oskeytype
declare OSKEY_F15: oskeytype
declare OSKEY_F16: oskeytype
declare OSKEY_F17: oskeytype
declare OSKEY_F18: oskeytype
declare OSKEY_F19: oskeytype
declare OSKEY_F20: oskeytype
declare OSKEY_F21: oskeytype
declare OSKEY_F22: oskeytype
declare OSKEY_F23: oskeytype
declare OSKEY_F24: oskeytype
declare OSKEY_NUMLOCK: oskeytype
declare OSKEY_SCROLLLOCK: oskeytype
declare OSKEY_OEM_NEC_EQUAL: oskeytype
declare OSKEY_OEM_FJ_JISHO: oskeytype
declare OSKEY_OEM_FJ_MASSHOU: oskeytype
declare OSKEY_OEM_FJ_TOUROKU: oskeytype
declare OSKEY_OEM_FJ_LOYA: oskeytype
declare OSKEY_OEM_FJ_ROYA: oskeytype
declare OSKEY_LSHIFT: oskeytype
declare OSKEY_RSHIFT: oskeytype
declare OSKEY_LCONTROL: oskeytype
declare OSKEY_RCONTROL: oskeytype
declare OSKEY_LALT: oskeytype
declare OSKEY_RALT: oskeytype
declare OSKEY_BROWSER_BACK: oskeytype
declare OSKEY_BROWSER_FORWARD: oskeytype
declare OSKEY_BROWSER_REFRESH: oskeytype
declare OSKEY_BROWSER_STOP: oskeytype
declare OSKEY_BROWSER_SEARCH: oskeytype
declare OSKEY_BROWSER_FAVORITES: oskeytype
declare OSKEY_BROWSER_HOME: oskeytype
declare OSKEY_VOLUME_MUTE: oskeytype
declare OSKEY_VOLUME_DOWN: oskeytype
declare OSKEY_VOLUME_UP: oskeytype
declare OSKEY_MEDIA_NEXT_TRACK: oskeytype
declare OSKEY_MEDIA_PREV_TRACK: oskeytype
declare OSKEY_MEDIA_STOP: oskeytype
declare OSKEY_MEDIA_PLAY_PAUSE: oskeytype
declare OSKEY_LAUNCH_MAIL: oskeytype
declare OSKEY_LAUNCH_MEDIA_SELECT: oskeytype
declare OSKEY_LAUNCH_APP1: oskeytype
declare OSKEY_LAUNCH_APP2: oskeytype
declare OSKEY_OEM_1: oskeytype
declare OSKEY_OEM_PLUS: oskeytype
declare OSKEY_OEM_COMMA: oskeytype
declare OSKEY_OEM_MINUS: oskeytype
declare OSKEY_OEM_PERIOD: oskeytype
declare OSKEY_OEM_2: oskeytype
declare OSKEY_OEM_3: oskeytype
declare OSKEY_OEM_4: oskeytype
declare OSKEY_OEM_5: oskeytype
declare OSKEY_OEM_6: oskeytype
declare OSKEY_OEM_7: oskeytype
declare OSKEY_OEM_8: oskeytype
declare OSKEY_OEM_AX: oskeytype
declare OSKEY_OEM_102: oskeytype
declare OSKEY_ICO_HELP: oskeytype
declare OSKEY_ICO_00: oskeytype
declare OSKEY_PROCESSKEY: oskeytype
declare OSKEY_ICO_CLEAR: oskeytype
declare OSKEY_PACKET: oskeytype
declare OSKEY_OEM_RESET: oskeytype
declare OSKEY_OEM_JUMP: oskeytype
declare OSKEY_OEM_PA1: oskeytype
declare OSKEY_OEM_PA2: oskeytype
declare OSKEY_OEM_PA3: oskeytype
declare OSKEY_OEM_WSCTRL: oskeytype
declare OSKEY_OEM_CUSEL: oskeytype
declare OSKEY_OEM_ATTN: oskeytype
declare OSKEY_OEM_FINISH: oskeytype
declare OSKEY_OEM_COPY: oskeytype
declare OSKEY_OEM_AUTO: oskeytype
declare OSKEY_OEM_ENLW: oskeytype
declare OSKEY_OEM_BACKTAB: oskeytype
declare OSKEY_ATTN: oskeytype
declare OSKEY_CRSEL: oskeytype
declare OSKEY_EXSEL: oskeytype
declare OSKEY_EREOF: oskeytype
declare OSKEY_PLAY: oskeytype
declare OSKEY_ZOOM: oskeytype
declare OSKEY_NONAME: oskeytype
declare OSKEY_PA1: oskeytype
declare OSKEY_OEM_CLEAR: oskeytype
declare METAKEY_NONE: number
declare METAKEY_SHIFT: number
declare METAKEY_CTRL: number
declare METAKEY_ALT: number
declare METAKEY_WINKEYS: number
declare ABILITY_IF_BUTTON_POSITION_NORMAL_X: abilityintegerfield
declare ABILITY_IF_BUTTON_POSITION_NORMAL_Y: abilityintegerfield
declare ABILITY_IF_BUTTON_POSITION_ACTIVATED_X: abilityintegerfield
declare ABILITY_IF_BUTTON_POSITION_ACTIVATED_Y: abilityintegerfield
declare ABILITY_IF_BUTTON_POSITION_RESEARCH_X: abilityintegerfield
declare ABILITY_IF_BUTTON_POSITION_RESEARCH_Y: abilityintegerfield
declare ABILITY_IF_MISSILE_SPEED: abilityintegerfield
declare ABILITY_IF_TARGET_ATTACHMENTS: abilityintegerfield
declare ABILITY_IF_CASTER_ATTACHMENTS: abilityintegerfield
declare ABILITY_IF_PRIORITY: abilityintegerfield
declare ABILITY_IF_LEVELS: abilityintegerfield
declare ABILITY_IF_REQUIRED_LEVEL: abilityintegerfield
declare ABILITY_IF_LEVEL_SKIP_REQUIREMENT: abilityintegerfield
declare ABILITY_BF_HERO_ABILITY: abilitybooleanfield
declare ABILITY_BF_ITEM_ABILITY: abilitybooleanfield
declare ABILITY_BF_CHECK_DEPENDENCIES: abilitybooleanfield
declare ABILITY_RF_ARF_MISSILE_ARC: abilityrealfield
declare ABILITY_SF_NAME: abilitystringfield
declare ABILITY_SF_ICON_ACTIVATED: abilitystringfield
declare ABILITY_SF_ICON_RESEARCH: abilitystringfield
declare ABILITY_SF_EFFECT_SOUND: abilitystringfield
declare ABILITY_SF_EFFECT_SOUND_LOOPING: abilitystringfield
declare ABILITY_ILF_MANA_COST: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_WAVES: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SHARDS: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_UNITS_TELEPORTED: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_COUNT_HWE2: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_IMAGES: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_CORPSES_RAISED_UAN1: abilityintegerlevelfield
declare ABILITY_ILF_MORPHING_FLAGS: abilityintegerlevelfield
declare ABILITY_ILF_STRENGTH_BONUS_NRG5: abilityintegerlevelfield
declare ABILITY_ILF_DEFENSE_BONUS_NRG6: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_TARGETS_HIT: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_TYPE_OFS1: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SUMMONED_UNITS_OSF2: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SUMMONED_UNITS_EFN1: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_CORPSES_RAISED_HRE1: abilityintegerlevelfield
declare ABILITY_ILF_STACK_FLAGS: abilityintegerlevelfield
declare ABILITY_ILF_MINIMUM_NUMBER_OF_UNITS: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_UNITS_NDP3: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_UNITS_CREATED_NRC2: abilityintegerlevelfield
declare ABILITY_ILF_SHIELD_LIFE: abilityintegerlevelfield
declare ABILITY_ILF_MANA_LOSS_AMS4: abilityintegerlevelfield
declare ABILITY_ILF_GOLD_PER_INTERVAL_BGM1: abilityintegerlevelfield
declare ABILITY_ILF_MAX_NUMBER_OF_MINERS: abilityintegerlevelfield
declare ABILITY_ILF_CARGO_CAPACITY: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_CREEP_LEVEL_DEV3: abilityintegerlevelfield
declare ABILITY_ILF_MAX_CREEP_LEVEL_DEV1: abilityintegerlevelfield
declare ABILITY_ILF_GOLD_PER_INTERVAL_EGM1: abilityintegerlevelfield
declare ABILITY_ILF_DEFENSE_REDUCTION: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_TYPE_FLA1: abilityintegerlevelfield
declare ABILITY_ILF_FLARE_COUNT: abilityintegerlevelfield
declare ABILITY_ILF_MAX_GOLD: abilityintegerlevelfield
declare ABILITY_ILF_MINING_CAPACITY: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_CORPSES_GYD1: abilityintegerlevelfield
declare ABILITY_ILF_DAMAGE_TO_TREE: abilityintegerlevelfield
declare ABILITY_ILF_LUMBER_CAPACITY: abilityintegerlevelfield
declare ABILITY_ILF_GOLD_CAPACITY: abilityintegerlevelfield
declare ABILITY_ILF_DEFENSE_INCREASE_INF2: abilityintegerlevelfield
declare ABILITY_ILF_INTERACTION_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_GOLD_COST_NDT1: abilityintegerlevelfield
declare ABILITY_ILF_LUMBER_COST_NDT2: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_TYPE_NDT3: abilityintegerlevelfield
declare ABILITY_ILF_STACKING_TYPE_POI4: abilityintegerlevelfield
declare ABILITY_ILF_STACKING_TYPE_POA5: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_CREEP_LEVEL_PLY1: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_CREEP_LEVEL_POS1: abilityintegerlevelfield
declare ABILITY_ILF_MOVEMENT_UPDATE_FREQUENCY_PRG1: abilityintegerlevelfield
declare ABILITY_ILF_ATTACK_UPDATE_FREQUENCY_PRG2: abilityintegerlevelfield
declare ABILITY_ILF_MANA_LOSS_PRG6: abilityintegerlevelfield
declare ABILITY_ILF_UNITS_SUMMONED_TYPE_ONE: abilityintegerlevelfield
declare ABILITY_ILF_UNITS_SUMMONED_TYPE_TWO: abilityintegerlevelfield
declare ABILITY_ILF_MAX_UNITS_SUMMONED: abilityintegerlevelfield
declare ABILITY_ILF_ALLOW_WHEN_FULL_REJ3: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_UNITS_CHARGED_TO_CASTER: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_UNITS_AFFECTED: abilityintegerlevelfield
declare ABILITY_ILF_DEFENSE_INCREASE_ROA2: abilityintegerlevelfield
declare ABILITY_ILF_MAX_UNITS_ROA7: abilityintegerlevelfield
declare ABILITY_ILF_ROOTED_WEAPONS: abilityintegerlevelfield
declare ABILITY_ILF_UPROOTED_WEAPONS: abilityintegerlevelfield
declare ABILITY_ILF_UPROOTED_DEFENSE_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_ACCUMULATION_STEP: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_OWLS: abilityintegerlevelfield
declare ABILITY_ILF_STACKING_TYPE_SPO4: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_UNITS: abilityintegerlevelfield
declare ABILITY_ILF_SPIDER_CAPACITY: abilityintegerlevelfield
declare ABILITY_ILF_INTERVALS_BEFORE_CHANGING_TREES: abilityintegerlevelfield
declare ABILITY_ILF_AGILITY_BONUS: abilityintegerlevelfield
declare ABILITY_ILF_INTELLIGENCE_BONUS: abilityintegerlevelfield
declare ABILITY_ILF_STRENGTH_BONUS_ISTR: abilityintegerlevelfield
declare ABILITY_ILF_ATTACK_BONUS: abilityintegerlevelfield
declare ABILITY_ILF_DEFENSE_BONUS_IDEF: abilityintegerlevelfield
declare ABILITY_ILF_SUMMON_1_AMOUNT: abilityintegerlevelfield
declare ABILITY_ILF_SUMMON_2_AMOUNT: abilityintegerlevelfield
declare ABILITY_ILF_EXPERIENCE_GAINED: abilityintegerlevelfield
declare ABILITY_ILF_HIT_POINTS_GAINED_IHPG: abilityintegerlevelfield
declare ABILITY_ILF_MANA_POINTS_GAINED_IMPG: abilityintegerlevelfield
declare ABILITY_ILF_HIT_POINTS_GAINED_IHP2: abilityintegerlevelfield
declare ABILITY_ILF_MANA_POINTS_GAINED_IMP2: abilityintegerlevelfield
declare ABILITY_ILF_DAMAGE_BONUS_DICE: abilityintegerlevelfield
declare ABILITY_ILF_ARMOR_PENALTY_IARP: abilityintegerlevelfield
declare ABILITY_ILF_ENABLED_ATTACK_INDEX_IOB5: abilityintegerlevelfield
declare ABILITY_ILF_LEVELS_GAINED: abilityintegerlevelfield
declare ABILITY_ILF_MAX_LIFE_GAINED: abilityintegerlevelfield
declare ABILITY_ILF_MAX_MANA_GAINED: abilityintegerlevelfield
declare ABILITY_ILF_GOLD_GIVEN: abilityintegerlevelfield
declare ABILITY_ILF_LUMBER_GIVEN: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_TYPE_IFA1: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_CREEP_LEVEL_ICRE: abilityintegerlevelfield
declare ABILITY_ILF_MOVEMENT_SPEED_BONUS: abilityintegerlevelfield
declare ABILITY_ILF_HIT_POINTS_REGENERATED_PER_SECOND: abilityintegerlevelfield
declare ABILITY_ILF_SIGHT_RANGE_BONUS: abilityintegerlevelfield
declare ABILITY_ILF_DAMAGE_PER_DURATION: abilityintegerlevelfield
declare ABILITY_ILF_MANA_USED_PER_SECOND: abilityintegerlevelfield
declare ABILITY_ILF_EXTRA_MANA_REQUIRED: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_RADIUS_IDET: abilityintegerlevelfield
declare ABILITY_ILF_MANA_LOSS_PER_UNIT_IDIM: abilityintegerlevelfield
declare ABILITY_ILF_DAMAGE_TO_SUMMONED_UNITS_IDID: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_UNITS_IREC: abilityintegerlevelfield
declare ABILITY_ILF_DELAY_AFTER_DEATH_SECONDS: abilityintegerlevelfield
declare ABILITY_ILF_RESTORED_LIFE: abilityintegerlevelfield
declare ABILITY_ILF_RESTORED_MANA__1_FOR_CURRENT: abilityintegerlevelfield
declare ABILITY_ILF_HIT_POINTS_RESTORED: abilityintegerlevelfield
declare ABILITY_ILF_MANA_POINTS_RESTORED: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_UNITS_ITPM: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_CORPSES_RAISED_CAD1: abilityintegerlevelfield
declare ABILITY_ILF_TERRAIN_DEFORMATION_DURATION_MS: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_UNITS: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_TYPE_DET1: abilityintegerlevelfield
declare ABILITY_ILF_GOLD_COST_PER_STRUCTURE: abilityintegerlevelfield
declare ABILITY_ILF_LUMBER_COST_PER_USE: abilityintegerlevelfield
declare ABILITY_ILF_DETECTION_TYPE_NSP3: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SWARM_UNITS: abilityintegerlevelfield
declare ABILITY_ILF_MAX_SWARM_UNITS_PER_TARGET: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SUMMONED_UNITS_NBA2: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_CREEP_LEVEL_NCH1: abilityintegerlevelfield
declare ABILITY_ILF_ATTACKS_PREVENTED: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_TARGETS_EFK3: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SUMMONED_UNITS_ESV1: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_CORPSES_EXH1: abilityintegerlevelfield
declare ABILITY_ILF_ITEM_CAPACITY: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_NUMBER_OF_TARGETS_SPL2: abilityintegerlevelfield
declare ABILITY_ILF_ALLOW_WHEN_FULL_IRL3: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_DISPELLED_UNITS: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_LURES: abilityintegerlevelfield
declare ABILITY_ILF_NEW_TIME_OF_DAY_HOUR: abilityintegerlevelfield
declare ABILITY_ILF_NEW_TIME_OF_DAY_MINUTE: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_UNITS_CREATED_MEC1: abilityintegerlevelfield
declare ABILITY_ILF_MINIMUM_SPELLS: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_SPELLS: abilityintegerlevelfield
declare ABILITY_ILF_DISABLED_ATTACK_INDEX: abilityintegerlevelfield
declare ABILITY_ILF_ENABLED_ATTACK_INDEX_GRA4: abilityintegerlevelfield
declare ABILITY_ILF_MAXIMUM_ATTACKS: abilityintegerlevelfield
declare ABILITY_ILF_BUILDING_TYPES_ALLOWED_NPR1: abilityintegerlevelfield
declare ABILITY_ILF_BUILDING_TYPES_ALLOWED_NSA1: abilityintegerlevelfield
declare ABILITY_ILF_ATTACK_MODIFICATION: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_COUNT_NPA5: abilityintegerlevelfield
declare ABILITY_ILF_UPGRADE_LEVELS: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_SUMMONED_UNITS_NDO2: abilityintegerlevelfield
declare ABILITY_ILF_BEASTS_PER_SECOND: abilityintegerlevelfield
declare ABILITY_ILF_TARGET_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_OPTIONS: abilityintegerlevelfield
declare ABILITY_ILF_ARMOR_PENALTY_NAB3: abilityintegerlevelfield
declare ABILITY_ILF_WAVE_COUNT_NHS6: abilityintegerlevelfield
declare ABILITY_ILF_MAX_CREEP_LEVEL_NTM3: abilityintegerlevelfield
declare ABILITY_ILF_MISSILE_COUNT: abilityintegerlevelfield
declare ABILITY_ILF_SPLIT_ATTACK_COUNT: abilityintegerlevelfield
declare ABILITY_ILF_GENERATION_COUNT: abilityintegerlevelfield
declare ABILITY_ILF_ROCK_RING_COUNT: abilityintegerlevelfield
declare ABILITY_ILF_WAVE_COUNT_NVC2: abilityintegerlevelfield
declare ABILITY_ILF_PREFER_HOSTILES_TAU1: abilityintegerlevelfield
declare ABILITY_ILF_PREFER_FRIENDLIES_TAU2: abilityintegerlevelfield
declare ABILITY_ILF_MAX_UNITS_TAU3: abilityintegerlevelfield
declare ABILITY_ILF_NUMBER_OF_PULSES: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPE_HWE1: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_UIN4: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_OSF1: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPE_EFNU: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPE_NBAU: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPE_NTOU: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPE_ESVU: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPES: abilityintegerlevelfield
declare ABILITY_ILF_SUMMONED_UNIT_TYPE_NDOU: abilityintegerlevelfield
declare ABILITY_ILF_ALTERNATE_FORM_UNIT_EMEU: abilityintegerlevelfield
declare ABILITY_ILF_PLAGUE_WARD_UNIT_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_ALLOWED_UNIT_TYPE_BTL1: abilityintegerlevelfield
declare ABILITY_ILF_NEW_UNIT_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_RESULTING_UNIT_TYPE_ENT1: abilityintegerlevelfield
declare ABILITY_ILF_CORPSE_UNIT_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_ALLOWED_UNIT_TYPE_LOA1: abilityintegerlevelfield
declare ABILITY_ILF_UNIT_TYPE_FOR_LIMIT_CHECK: abilityintegerlevelfield
declare ABILITY_ILF_WARD_UNIT_TYPE_STAU: abilityintegerlevelfield
declare ABILITY_ILF_EFFECT_ABILITY: abilityintegerlevelfield
declare ABILITY_ILF_CONVERSION_UNIT: abilityintegerlevelfield
declare ABILITY_ILF_UNIT_TO_PRESERVE: abilityintegerlevelfield
declare ABILITY_ILF_UNIT_TYPE_ALLOWED: abilityintegerlevelfield
declare ABILITY_ILF_SWARM_UNIT_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_RESULTING_UNIT_TYPE_COAU: abilityintegerlevelfield
declare ABILITY_ILF_UNIT_TYPE_EXHU: abilityintegerlevelfield
declare ABILITY_ILF_WARD_UNIT_TYPE_HWDU: abilityintegerlevelfield
declare ABILITY_ILF_LURE_UNIT_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_UNIT_TYPE_IPMU: abilityintegerlevelfield
declare ABILITY_ILF_FACTORY_UNIT_ID: abilityintegerlevelfield
declare ABILITY_ILF_SPAWN_UNIT_ID_NFYU: abilityintegerlevelfield
declare ABILITY_ILF_DESTRUCTIBLE_ID: abilityintegerlevelfield
declare ABILITY_ILF_UPGRADE_TYPE: abilityintegerlevelfield
declare ABILITY_ILF_MIND_CONTROLLED_UNIT_LIMIT: abilityintegerlevelfield
declare ABILITY_ILF_DAMAGE_STRENGTH_MODIFIER_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_MAX_TARGETS_HIT: abilityintegerlevelfield
declare ABILITY_ILF_ATTACK_SPEED_REDUCTION_PERCENT_SWP9: abilityintegerlevelfield
declare ABILITY_ILF_ALLY_PASSIVE_STAT_AMPLIFY_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_ATTACK_SPEED_GAIN_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_MOVEMENT_SPEED_GAIN_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_HEALTH_COST_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_BONUS_STRENGTH_UVG2: abilityintegerlevelfield
declare ABILITY_ILF_BONUS_RESOLVE_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_BONUS_LIFE_STEAL_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_BONUS_SPELL_VAMP_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_DOUBLE_BONUS_BELOW_HEALTH_PERCENT: abilityintegerlevelfield
declare ABILITY_ILF_MAX_CHARGES_UBR3: abilityintegerlevelfield
declare ABILITY_ILF_STACKS_REQUIRED: abilityintegerlevelfield
declare ABILITY_ILF_MAX_ATTACK_SPEED_STACKS: abilityintegerlevelfield
declare ABILITY_ILF_MAX_CHARGES_UWF1: abilityintegerlevelfield
declare ABILITY_ILF_TARGET_ARMOR_REDUCTION: abilityintegerlevelfield
declare ABILITY_RLF_CASTING_TIME: abilityreallevelfield
declare ABILITY_RLF_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_DURATION_HERO: abilityreallevelfield
declare ABILITY_RLF_COOLDOWN: abilityreallevelfield
declare ABILITY_RLF_AREA_OF_EFFECT: abilityreallevelfield
declare ABILITY_RLF_CAST_RANGE: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_HBZ2: abilityreallevelfield
declare ABILITY_RLF_BUILDING_REDUCTION_HBZ4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_HBZ5: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_DAMAGE_PER_WAVE: abilityreallevelfield
declare ABILITY_RLF_MANA_REGENERATION_INCREASE: abilityreallevelfield
declare ABILITY_RLF_CASTING_DELAY: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_OWW1: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_REDUCTION_OWW2: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_CRITICAL_STRIKE: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_MULTIPLIER_OCR2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_OCR3: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_EVADE_OCR4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_PERCENT_OMI2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_TAKEN_PERCENT_OMI3: abilityreallevelfield
declare ABILITY_RLF_ANIMATION_DELAY: abilityreallevelfield
declare ABILITY_RLF_TRANSITION_TIME: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_INCREASE_PERCENT_OWK2: abilityreallevelfield
declare ABILITY_RLF_BACKSTAB_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_AMOUNT_HEALED_DAMAGED_UDC1: abilityreallevelfield
declare ABILITY_RLF_LIFE_CONVERTED_TO_MANA: abilityreallevelfield
declare ABILITY_RLF_LIFE_CONVERTED_TO_LIFE: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_INCREASE_PERCENT_UAU1: abilityreallevelfield
declare ABILITY_RLF_LIFE_REGENERATION_INCREASE_PERCENT: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_EVADE_EEV1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_INTERVAL: abilityreallevelfield
declare ABILITY_RLF_MANA_DRAINED_PER_SECOND_EIM2: abilityreallevelfield
declare ABILITY_RLF_BUFFER_MANA_REQUIRED: abilityreallevelfield
declare ABILITY_RLF_MAX_MANA_DRAINED: abilityreallevelfield
declare ABILITY_RLF_BOLT_DELAY: abilityreallevelfield
declare ABILITY_RLF_BOLT_LIFETIME: abilityreallevelfield
declare ABILITY_RLF_ALTITUDE_ADJUSTMENT_DURATION: abilityreallevelfield
declare ABILITY_RLF_LANDING_DELAY_TIME: abilityreallevelfield
declare ABILITY_RLF_ALTERNATE_FORM_HIT_POINT_BONUS: abilityreallevelfield
declare ABILITY_RLF_MOVE_SPEED_BONUS_INFO_PANEL_ONLY: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_BONUS_INFO_PANEL_ONLY: abilityreallevelfield
declare ABILITY_RLF_LIFE_REGENERATION_RATE_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_STUN_DURATION_USL1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_DAMAGE_STOLEN_PERCENT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_UCS1: abilityreallevelfield
declare ABILITY_RLF_MAX_DAMAGE_UCS2: abilityreallevelfield
declare ABILITY_RLF_DISTANCE_UCS3: abilityreallevelfield
declare ABILITY_RLF_FINAL_AREA_UCS4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_UIN1: abilityreallevelfield
declare ABILITY_RLF_DURATION: abilityreallevelfield
declare ABILITY_RLF_IMPACT_DELAY: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_TARGET_OCL1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_REDUCTION_PER_TARGET: abilityreallevelfield
declare ABILITY_RLF_EFFECT_DELAY_OEQ1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_TO_BUILDINGS: abilityreallevelfield
declare ABILITY_RLF_UNITS_SLOWED_PERCENT: abilityreallevelfield
declare ABILITY_RLF_FINAL_AREA_OEQ4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_EER1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_TO_ATTACKERS: abilityreallevelfield
declare ABILITY_RLF_LIFE_HEALED: abilityreallevelfield
declare ABILITY_RLF_HEAL_INTERVAL: abilityreallevelfield
declare ABILITY_RLF_BUILDING_REDUCTION_ETQ3: abilityreallevelfield
declare ABILITY_RLF_INITIAL_IMMUNITY_DURATION: abilityreallevelfield
declare ABILITY_RLF_MAX_LIFE_DRAINED_PER_SECOND_PERCENT: abilityreallevelfield
declare ABILITY_RLF_BUILDING_REDUCTION_UDD2: abilityreallevelfield
declare ABILITY_RLF_ARMOR_DURATION: abilityreallevelfield
declare ABILITY_RLF_ARMOR_BONUS_UFA2: abilityreallevelfield
declare ABILITY_RLF_AREA_OF_EFFECT_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_SPECIFIC_TARGET_DAMAGE_UFN2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_HFA1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_ESF1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_INTERVAL_ESF2: abilityreallevelfield
declare ABILITY_RLF_BUILDING_REDUCTION_ESF3: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_DEFENSE_BONUS_HAV1: abilityreallevelfield
declare ABILITY_RLF_HIT_POINT_BONUS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_HAV3: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_REDUCTION_HAV4: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_BASH: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_MULTIPLIER_HBH2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_HBH3: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_MISS_HBH4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_HTB1: abilityreallevelfield
declare ABILITY_RLF_AOE_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_SPECIFIC_TARGET_DAMAGE_HTC2: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_PERCENT_HTC3: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_PERCENT_HTC4: abilityreallevelfield
declare ABILITY_RLF_ARMOR_BONUS_HAD1: abilityreallevelfield
declare ABILITY_RLF_AMOUNT_HEALED_DAMAGED_HHB1: abilityreallevelfield
declare ABILITY_RLF_EXTRA_DAMAGE_HCA1: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_HCA2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_HCA3: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_INCREASE_PERCENT_OAE1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_INCREASE_PERCENT_OAE2: abilityreallevelfield
declare ABILITY_RLF_REINCARNATION_DELAY: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_OSH1: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_DAMAGE_OSH2: abilityreallevelfield
declare ABILITY_RLF_DISTANCE_OSH3: abilityreallevelfield
declare ABILITY_RLF_FINAL_AREA_OSH4: abilityreallevelfield
declare ABILITY_RLF_GRAPHIC_DELAY_NFD1: abilityreallevelfield
declare ABILITY_RLF_GRAPHIC_DURATION_NFD2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_NFD3: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DAMAGE_AMS1: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_REDUCTION_AMS2: abilityreallevelfield
declare ABILITY_RLF_AURA_DURATION: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_APL2: abilityreallevelfield
declare ABILITY_RLF_DURATION_OF_PLAGUE_WARD: abilityreallevelfield
declare ABILITY_RLF_AMOUNT_OF_HIT_POINTS_REGENERATED: abilityreallevelfield
declare ABILITY_RLF_ATTACK_DAMAGE_INCREASE_AKB1: abilityreallevelfield
declare ABILITY_RLF_MANA_LOSS_ADM1: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DAMAGE_ADM2: abilityreallevelfield
declare ABILITY_RLF_EXPANSION_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_INTERVAL_DURATION_BGM2: abilityreallevelfield
declare ABILITY_RLF_RADIUS_OF_MINING_RING: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_INCREASE_PERCENT_BLO1: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_INCREASE_PERCENT_BLO2: abilityreallevelfield
declare ABILITY_RLF_SCALING_FACTOR: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_PER_SECOND_CAN1: abilityreallevelfield
declare ABILITY_RLF_MAX_HIT_POINTS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_DEV2: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_UPDATE_FREQUENCY_CHD1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_UPDATE_FREQUENCY_CHD2: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DAMAGE_CHD3: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_PERCENT_CRI1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_PERCENT_CRI2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_REDUCTION_CRI3: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_MISS_CRS: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_RADIUS_DDA1: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_AMOUNT_DDA2: abilityreallevelfield
declare ABILITY_RLF_PARTIAL_DAMAGE_RADIUS: abilityreallevelfield
declare ABILITY_RLF_PARTIAL_DAMAGE_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_BUILDING_DAMAGE_FACTOR_SDS1: abilityreallevelfield
declare ABILITY_RLF_MAX_DAMAGE_UCO5: abilityreallevelfield
declare ABILITY_RLF_MOVE_SPEED_BONUS_UCO6: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_TAKEN_PERCENT_DEF1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_PERCENT_DEF2: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_DEF3: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_DEF4: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_REDUCTION_DEF5: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_DEFLECT: abilityreallevelfield
declare ABILITY_RLF_DEFLECT_DAMAGE_TAKEN_PIERCING: abilityreallevelfield
declare ABILITY_RLF_DEFLECT_DAMAGE_TAKEN_SPELLS: abilityreallevelfield
declare ABILITY_RLF_RIP_DELAY: abilityreallevelfield
declare ABILITY_RLF_EAT_DELAY: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_GAINED_EAT3: abilityreallevelfield
declare ABILITY_RLF_AIR_UNIT_LOWER_DURATION: abilityreallevelfield
declare ABILITY_RLF_AIR_UNIT_HEIGHT: abilityreallevelfield
declare ABILITY_RLF_MELEE_ATTACK_RANGE: abilityreallevelfield
declare ABILITY_RLF_INTERVAL_DURATION_EGM2: abilityreallevelfield
declare ABILITY_RLF_EFFECT_DELAY_FLA2: abilityreallevelfield
declare ABILITY_RLF_MINING_DURATION: abilityreallevelfield
declare ABILITY_RLF_RADIUS_OF_GRAVESTONES: abilityreallevelfield
declare ABILITY_RLF_RADIUS_OF_CORPSES: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_GAINED_HEA1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_INCREASE_PERCENT_INF1: abilityreallevelfield
declare ABILITY_RLF_AUTOCAST_RANGE: abilityreallevelfield
declare ABILITY_RLF_LIFE_REGEN_RATE: abilityreallevelfield
declare ABILITY_RLF_GRAPHIC_DELAY_LIT1: abilityreallevelfield
declare ABILITY_RLF_GRAPHIC_DURATION_LIT2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_LSH1: abilityreallevelfield
declare ABILITY_RLF_MANA_GAINED: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_GAINED_MBT2: abilityreallevelfield
declare ABILITY_RLF_AUTOCAST_REQUIREMENT: abilityreallevelfield
declare ABILITY_RLF_WATER_HEIGHT: abilityreallevelfield
declare ABILITY_RLF_ACTIVATION_DELAY_MIN1: abilityreallevelfield
declare ABILITY_RLF_INVISIBILITY_TRANSITION_TIME: abilityreallevelfield
declare ABILITY_RLF_ACTIVATION_RADIUS: abilityreallevelfield
declare ABILITY_RLF_AMOUNT_REGENERATED: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_POI1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_POI2: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_POI3: abilityreallevelfield
declare ABILITY_RLF_EXTRA_DAMAGE_POA1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_POA2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_POA3: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_POA4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_AMPLIFICATION: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_STOMP_PERCENT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_WAR2: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_RADIUS_WAR3: abilityreallevelfield
declare ABILITY_RLF_HALF_DAMAGE_RADIUS_WAR4: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DAMAGE_PRG3: abilityreallevelfield
declare ABILITY_RLF_UNIT_PAUSE_DURATION: abilityreallevelfield
declare ABILITY_RLF_HERO_PAUSE_DURATION: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_GAINED_REJ1: abilityreallevelfield
declare ABILITY_RLF_MANA_POINTS_GAINED_REJ2: abilityreallevelfield
declare ABILITY_RLF_MINIMUM_LIFE_REQUIRED: abilityreallevelfield
declare ABILITY_RLF_MINIMUM_MANA_REQUIRED: abilityreallevelfield
declare ABILITY_RLF_REPAIR_COST_RATIO: abilityreallevelfield
declare ABILITY_RLF_REPAIR_TIME_RATIO: abilityreallevelfield
declare ABILITY_RLF_POWERBUILD_COST: abilityreallevelfield
declare ABILITY_RLF_POWERBUILD_RATE: abilityreallevelfield
declare ABILITY_RLF_NAVAL_RANGE_BONUS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_INCREASE_PERCENT_ROA1: abilityreallevelfield
declare ABILITY_RLF_LIFE_REGENERATION_RATE: abilityreallevelfield
declare ABILITY_RLF_MANA_REGEN: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_INCREASE: abilityreallevelfield
declare ABILITY_RLF_SALVAGE_COST_RATIO: abilityreallevelfield
declare ABILITY_RLF_IN_FLIGHT_SIGHT_RADIUS: abilityreallevelfield
declare ABILITY_RLF_HOVERING_SIGHT_RADIUS: abilityreallevelfield
declare ABILITY_RLF_HOVERING_HEIGHT: abilityreallevelfield
declare ABILITY_RLF_DURATION_OF_OWLS: abilityreallevelfield
declare ABILITY_RLF_FADE_DURATION: abilityreallevelfield
declare ABILITY_RLF_DAY_NIGHT_DURATION: abilityreallevelfield
declare ABILITY_RLF_ACTION_DURATION: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_SLO1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_SLO2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_SPO1: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_SPO2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_SPO3: abilityreallevelfield
declare ABILITY_RLF_ACTIVATION_DELAY_STA1: abilityreallevelfield
declare ABILITY_RLF_DETECTION_RADIUS_STA2: abilityreallevelfield
declare ABILITY_RLF_DETONATION_RADIUS: abilityreallevelfield
declare ABILITY_RLF_STUN_DURATION_STA4: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_BONUS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_UHF2: abilityreallevelfield
declare ABILITY_RLF_LUMBER_PER_INTERVAL: abilityreallevelfield
declare ABILITY_RLF_ART_ATTACHMENT_HEIGHT: abilityreallevelfield
declare ABILITY_RLF_TELEPORT_AREA_WIDTH: abilityreallevelfield
declare ABILITY_RLF_TELEPORT_AREA_HEIGHT: abilityreallevelfield
declare ABILITY_RLF_LIFE_STOLEN_PER_ATTACK: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_IDAM: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_HIT_UNITS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_HIT_HEROS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_HIT_SUMMONS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_DELAY_FOR_TARGET_EFFECT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_PERCENT_OF_NORMAL: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_RECEIVED_MULTIPLIER: abilityreallevelfield
declare ABILITY_RLF_MANA_REGENERATION_BONUS_AS_FRACTION_OF_NORMAL: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_INCREASE_ISPI: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_IDPS: abilityreallevelfield
declare ABILITY_RLF_ATTACK_DAMAGE_INCREASE_CAC1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_COR1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_INCREASE_ISX1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_WRS1: abilityreallevelfield
declare ABILITY_RLF_TERRAIN_DEFORMATION_AMPLITUDE: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_CTC1: abilityreallevelfield
declare ABILITY_RLF_EXTRA_DAMAGE_TO_TARGET: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_CTC3: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_CTC4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_CTB1: abilityreallevelfield
declare ABILITY_RLF_CASTING_DELAY_SECONDS: abilityreallevelfield
declare ABILITY_RLF_MANA_LOSS_PER_UNIT_DTN1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_TO_SUMMONED_UNITS_DTN2: abilityreallevelfield
declare ABILITY_RLF_TRANSITION_TIME_SECONDS: abilityreallevelfield
declare ABILITY_RLF_MANA_DRAINED_PER_SECOND_NMR1: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_REDUCE_DAMAGE_PERCENT: abilityreallevelfield
declare ABILITY_RLF_MINIMUM_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_IGNORED_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_DEALT: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_INTERVAL: abilityreallevelfield
declare ABILITY_RLF_HALF_DAMAGE_DEALT: abilityreallevelfield
declare ABILITY_RLF_HALF_DAMAGE_INTERVAL: abilityreallevelfield
declare ABILITY_RLF_BUILDING_REDUCTION_HFS5: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_DAMAGE_HFS6: abilityreallevelfield
declare ABILITY_RLF_MANA_PER_HIT_POINT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_ABSORBED_PERCENT: abilityreallevelfield
declare ABILITY_RLF_WAVE_DISTANCE: abilityreallevelfield
declare ABILITY_RLF_WAVE_TIME_SECONDS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DEALT_UIM3: abilityreallevelfield
declare ABILITY_RLF_AIR_TIME_SECONDS_UIM4: abilityreallevelfield
declare ABILITY_RLF_UNIT_RELEASE_INTERVAL_SECONDS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_RETURN_FACTOR: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_RETURN_THRESHOLD: abilityreallevelfield
declare ABILITY_RLF_RETURNED_DAMAGE_FACTOR: abilityreallevelfield
declare ABILITY_RLF_RECEIVED_DAMAGE_FACTOR: abilityreallevelfield
declare ABILITY_RLF_DEFENSE_BONUS_UTS3: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_NBA1: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DURATION_SECONDS_NBA3: abilityreallevelfield
declare ABILITY_RLF_MANA_PER_SUMMONED_HITPOINT: abilityreallevelfield
declare ABILITY_RLF_CHARGE_FOR_CURRENT_LIFE: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_DRAINED: abilityreallevelfield
declare ABILITY_RLF_MANA_POINTS_DRAINED: abilityreallevelfield
declare ABILITY_RLF_DRAIN_INTERVAL_SECONDS: abilityreallevelfield
declare ABILITY_RLF_LIFE_TRANSFERRED_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_MANA_TRANSFERRED_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_BONUS_LIFE_FACTOR: abilityreallevelfield
declare ABILITY_RLF_BONUS_LIFE_DECAY: abilityreallevelfield
declare ABILITY_RLF_BONUS_MANA_FACTOR: abilityreallevelfield
declare ABILITY_RLF_BONUS_MANA_DECAY: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_MISS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_MODIFIER: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_MODIFIER: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_TDG1: abilityreallevelfield
declare ABILITY_RLF_MEDIUM_DAMAGE_RADIUS_TDG2: abilityreallevelfield
declare ABILITY_RLF_MEDIUM_DAMAGE_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_SMALL_DAMAGE_RADIUS_TDG4: abilityreallevelfield
declare ABILITY_RLF_SMALL_DAMAGE_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_AIR_TIME_SECONDS_TSP1: abilityreallevelfield
declare ABILITY_RLF_MINIMUM_HIT_INTERVAL_SECONDS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_NBF5: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_RANGE: abilityreallevelfield
declare ABILITY_RLF_MINIMUM_RANGE: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_TARGET_EFK1: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_TOTAL_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_SPEED_ADJUSTMENT: abilityreallevelfield
declare ABILITY_RLF_DECAYING_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_FACTOR_ESH2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_FACTOR_ESH3: abilityreallevelfield
declare ABILITY_RLF_DECAY_POWER: abilityreallevelfield
declare ABILITY_RLF_INITIAL_DAMAGE_ESH5: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_LIFE_ABSORBED: abilityreallevelfield
declare ABILITY_RLF_MAXIMUM_MANA_ABSORBED: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_INCREASE_BSK1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_INCREASE_BSK2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_TAKEN_INCREASE: abilityreallevelfield
declare ABILITY_RLF_LIFE_PER_UNIT: abilityreallevelfield
declare ABILITY_RLF_MANA_PER_UNIT: abilityreallevelfield
declare ABILITY_RLF_LIFE_PER_BUFF: abilityreallevelfield
declare ABILITY_RLF_MANA_PER_BUFF: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DAMAGE_DVM5: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_FAK1: abilityreallevelfield
declare ABILITY_RLF_MEDIUM_DAMAGE_FACTOR_FAK2: abilityreallevelfield
declare ABILITY_RLF_SMALL_DAMAGE_FACTOR_FAK3: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_RADIUS_FAK4: abilityreallevelfield
declare ABILITY_RLF_HALF_DAMAGE_RADIUS_FAK5: abilityreallevelfield
declare ABILITY_RLF_EXTRA_DAMAGE_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_LIQ2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_LIQ3: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_FACTOR: abilityreallevelfield
declare ABILITY_RLF_UNIT_DAMAGE_PER_MANA_POINT: abilityreallevelfield
declare ABILITY_RLF_HERO_DAMAGE_PER_MANA_POINT: abilityreallevelfield
declare ABILITY_RLF_UNIT_MAXIMUM_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_HERO_MAXIMUM_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_COOLDOWN: abilityreallevelfield
declare ABILITY_RLF_DISTRIBUTED_DAMAGE_FACTOR_SPL1: abilityreallevelfield
declare ABILITY_RLF_LIFE_REGENERATED: abilityreallevelfield
declare ABILITY_RLF_MANA_REGENERATED: abilityreallevelfield
declare ABILITY_RLF_MANA_LOSS_PER_UNIT_IDC1: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DAMAGE_IDC2: abilityreallevelfield
declare ABILITY_RLF_ACTIVATION_DELAY_IMO2: abilityreallevelfield
declare ABILITY_RLF_LURE_INTERVAL_SECONDS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_ISR1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_REDUCTION_ISR2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_IPV1: abilityreallevelfield
declare ABILITY_RLF_LIFE_STEAL_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_LIFE_RESTORED_FACTOR: abilityreallevelfield
declare ABILITY_RLF_MANA_RESTORED_FACTOR: abilityreallevelfield
declare ABILITY_RLF_ATTACH_DELAY: abilityreallevelfield
declare ABILITY_RLF_REMOVE_DELAY: abilityreallevelfield
declare ABILITY_RLF_HERO_REGENERATION_DELAY: abilityreallevelfield
declare ABILITY_RLF_UNIT_REGENERATION_DELAY: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_REDUCTION_NSA4: abilityreallevelfield
declare ABILITY_RLF_HIT_POINTS_PER_SECOND_NSA5: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_TO_SUMMONED_UNITS_IXS1: abilityreallevelfield
declare ABILITY_RLF_MAGIC_DAMAGE_REDUCTION_IXS2: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DURATION: abilityreallevelfield
declare ABILITY_RLF_SHIELD_COOLDOWN_TIME: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_NDO1: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_UNIT_DURATION_SECONDS_NDO3: abilityreallevelfield
declare ABILITY_RLF_MEDIUM_DAMAGE_RADIUS_FLK1: abilityreallevelfield
declare ABILITY_RLF_SMALL_DAMAGE_RADIUS_FLK2: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_AMOUNT_FLK3: abilityreallevelfield
declare ABILITY_RLF_MEDIUM_DAMAGE_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_SMALL_DAMAGE_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_PERCENT_HBN1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_PERCENT_HBN2: abilityreallevelfield
declare ABILITY_RLF_MAX_MANA_DRAINED_UNITS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_RATIO_UNITS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_MAX_MANA_DRAINED_HEROS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_RATIO_HEROS_PERCENT: abilityreallevelfield
declare ABILITY_RLF_SUMMONED_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_DISTRIBUTED_DAMAGE_FACTOR_NCA1: abilityreallevelfield
declare ABILITY_RLF_INITIAL_DAMAGE_PXF1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_PXF2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PER_SECOND_MLS1: abilityreallevelfield
declare ABILITY_RLF_BEAST_COLLISION_RADIUS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_AMOUNT_NST3: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_RADIUS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DELAY: abilityreallevelfield
declare ABILITY_RLF_FOLLOW_THROUGH_TIME: abilityreallevelfield
declare ABILITY_RLF_ART_DURATION: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_PERCENT_NAB1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_PERCENT_NAB2: abilityreallevelfield
declare ABILITY_RLF_PRIMARY_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_SECONDARY_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_INTERVAL_NAB6: abilityreallevelfield
declare ABILITY_RLF_GOLD_COST_FACTOR: abilityreallevelfield
declare ABILITY_RLF_LUMBER_COST_FACTOR: abilityreallevelfield
declare ABILITY_RLF_MOVE_SPEED_BONUS_NEG1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_NEG2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_AMOUNT_NCS1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_INTERVAL_NCS2: abilityreallevelfield
declare ABILITY_RLF_MAX_DAMAGE_NCS4: abilityreallevelfield
declare ABILITY_RLF_BUILDING_DAMAGE_FACTOR_NCS5: abilityreallevelfield
declare ABILITY_RLF_EFFECT_DURATION: abilityreallevelfield
declare ABILITY_RLF_SPAWN_INTERVAL_NSY1: abilityreallevelfield
declare ABILITY_RLF_SPAWN_UNIT_DURATION: abilityreallevelfield
declare ABILITY_RLF_SPAWN_UNIT_OFFSET: abilityreallevelfield
declare ABILITY_RLF_LEASH_RANGE_NSY5: abilityreallevelfield
declare ABILITY_RLF_SPAWN_INTERVAL_NFY1: abilityreallevelfield
declare ABILITY_RLF_LEASH_RANGE_NFY2: abilityreallevelfield
declare ABILITY_RLF_CHANCE_TO_DEMOLISH: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_MULTIPLIER_BUILDINGS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_MULTIPLIER_UNITS: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_MULTIPLIER_HEROES: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_MULTIPLIER: abilityreallevelfield
declare ABILITY_RLF_DEATH_DAMAGE_FULL_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_DEATH_DAMAGE_FULL_AREA: abilityreallevelfield
declare ABILITY_RLF_DEATH_DAMAGE_HALF_AMOUNT: abilityreallevelfield
declare ABILITY_RLF_DEATH_DAMAGE_HALF_AREA: abilityreallevelfield
declare ABILITY_RLF_DEATH_DAMAGE_DELAY: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_AMOUNT_NSO1: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PERIOD: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PENALTY: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_PERCENT_NSO4: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_PERCENT_NSO5: abilityreallevelfield
declare ABILITY_RLF_SPLIT_DELAY: abilityreallevelfield
declare ABILITY_RLF_MAX_HITPOINT_FACTOR: abilityreallevelfield
declare ABILITY_RLF_LIFE_DURATION_SPLIT_BONUS: abilityreallevelfield
declare ABILITY_RLF_WAVE_INTERVAL: abilityreallevelfield
declare ABILITY_RLF_BUILDING_DAMAGE_FACTOR_NVC4: abilityreallevelfield
declare ABILITY_RLF_FULL_DAMAGE_AMOUNT_NVC5: abilityreallevelfield
declare ABILITY_RLF_HALF_DAMAGE_FACTOR: abilityreallevelfield
declare ABILITY_RLF_INTERVAL_BETWEEN_PULSES: abilityreallevelfield
declare ABILITY_RLF_ALLY_HEALING_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_ENEMY_DAMAGE_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_ENEMY_HEALING_REDUCTION_PERCENT: abilityreallevelfield
declare ABILITY_RLF_ALLY_HEALING_BASE: abilityreallevelfield
declare ABILITY_RLF_HEALING_PER_DEBUFF_REMOVED: abilityreallevelfield
declare ABILITY_RLF_ALLY_BUFF_DURATION: abilityreallevelfield
declare ABILITY_RLF_ALLY_DAMAGE_BONUS_PERCENT_BASE: abilityreallevelfield
declare ABILITY_RLF_ALLY_DAMAGE_BONUS_PERCENT_PER_DEBUFF_REMOVED: abilityreallevelfield
declare ABILITY_RLF_ENEMY_STUN_DURATION: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_TO_SUMMONS: abilityreallevelfield
declare ABILITY_RLF_ALLY_PERCENT_MAGIC_RESIST_INCREASE: abilityreallevelfield
declare ABILITY_RLF_ALLY_PERCENT_HEALING_INCREASE: abilityreallevelfield
declare ABILITY_RLF_ALLY_PERCENT_COOLDOWN_DECREASE: abilityreallevelfield
declare ABILITY_RLF_ENEMY_PERCENT_MAGIC_RESIST_DECREASE: abilityreallevelfield
declare ABILITY_RLF_ENEMY_PERCENT_HEALING_DECREASE: abilityreallevelfield
declare ABILITY_RLF_ENEMY_PERCENT_COOLDOWN_INCREASE: abilityreallevelfield
declare ABILITY_RLF_ALLY_FLAT_MANA_REGEN: abilityreallevelfield
declare ABILITY_RLF_DASH_SPEED: abilityreallevelfield
declare ABILITY_RLF_DASH_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_BONUS_CRITICAL_STRIKE: abilityreallevelfield
declare ABILITY_RLF_NORMAL_BONUS_CRITICAL_STRIKE_DURATION: abilityreallevelfield
declare ABILITY_RLF_HERO_BONUS_CRITICAL_STRIKE_DURATION: abilityreallevelfield
declare ABILITY_RLF_STUN_DURATION_ENS4: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_PERCENT_ENS5: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_TAKEN_PERCENT_ENS6: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_SWP1: abilityreallevelfield
declare ABILITY_RLF_ATTACK_DISTANCE_SWP2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_ANGLE_SWP3: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_DELAY_SWP4: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_HSL1: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_PERCENT_AGAINST_DEBUFFED: abilityreallevelfield
declare ABILITY_RLF_HEAL_PERCENT_ON_DAMAGE_DEALT: abilityreallevelfield
declare ABILITY_RLF_TARGET_INTERSECT_RADIUS: abilityreallevelfield
declare ABILITY_RLF_BURN_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_BURN_DAMAGE_PULSE_FREQUENCY: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_TO_SUMMONS: abilityreallevelfield
declare ABILITY_RLF_HEAL_AMOUNT_TO_ALLY_UNITS: abilityreallevelfield
declare ABILITY_RLF_DEFENSE_HIC1: abilityreallevelfield
declare ABILITY_RLF_SPELL_DAMAGE_RESISTANCE: abilityreallevelfield
declare ABILITY_RLF_HEALING_HIC4: abilityreallevelfield
declare ABILITY_RLF_EXPLOSION_DAMAGE: abilityreallevelfield
declare ABILITY_RLF_HEALING_PER_TARGET_HIT: abilityreallevelfield
declare ABILITY_RLF_ARMOR_REDUCTION_SWP8: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_PERCENT_OF_TARGET_MAX_HEALTH: abilityreallevelfield
declare ABILITY_RLF_COOLDOWN_REDUCTION_ON_HIT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BONUS_HHR1: abilityreallevelfield
declare ABILITY_RLF_STUN_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_STUN_DURATION_HERO: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_DEBUFF_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_DEBUFF_DURATION_HERO: abilityreallevelfield
declare ABILITY_RLF_DEBUFF_BONUS_DAMAGE_RECEIVED_PERCENT: abilityreallevelfield
declare ABILITY_RLF_DEFENSE_INCREASE: abilityreallevelfield
declare ABILITY_RLF_DEFENSE_CAP: abilityreallevelfield
declare ABILITY_RLF_MAGIC_RESISTANCE_AT_CAP: abilityreallevelfield
declare ABILITY_RLF_BONUS_ATTACK_DAMAGE_PERCENT_AT_CAP: abilityreallevelfield
declare ABILITY_RLF_ARMOR_REDUCTION_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_ARMOR_REDUCTION_DURATION_HERO: abilityreallevelfield
declare ABILITY_RLF_ALLY_INSTANT_HEAL: abilityreallevelfield
declare ABILITY_RLF_ALLY_HEAL_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_ALLY_MANA_RESTORE: abilityreallevelfield
declare ABILITY_RLF_ALLY_PASSIVE_COOLDOWN: abilityreallevelfield
declare ABILITY_RLF_ALLY_PASSIVE_DURATION: abilityreallevelfield
declare ABILITY_RLF_PASSIVE_RADIUS: abilityreallevelfield
declare ABILITY_RLF_MIND_CONTROL_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_EXPLOSION_RADIUS_MCRD: abilityreallevelfield
declare ABILITY_RLF_EXPLOSION_RADIUS_SFRD: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_REDUCTION_PERCENT_BLD1: abilityreallevelfield
declare ABILITY_RLF_MOVEMENT_SPEED_REDUCTION_PERCENT_BLD2: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_INCREASE_PERCENT_BLD3: abilityreallevelfield
declare ABILITY_RLF_ON_DAMAGE_TAKEN_BONUS_DURATION: abilityreallevelfield
declare ABILITY_RLF_SWEEP_COOLDOWN_REDUCTION_ON_HIT: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_REFLECTION_PERCENT: abilityreallevelfield
declare ABILITY_RLF_FLAT_DAMAGE_REFLECTION: abilityreallevelfield
declare ABILITY_RLF_ABILITY_SPEED_INCREASE_PERCENT: abilityreallevelfield
declare ABILITY_RLF_SHIELD_HEALTH: abilityreallevelfield
declare ABILITY_RLF_SHIELD_REFLECT_PERCENT: abilityreallevelfield
declare ABILITY_RLF_SHIELD_DURATION: abilityreallevelfield
declare ABILITY_RLF_TAUNTED_DEFENSE_REDUCTION: abilityreallevelfield
declare ABILITY_RLF_BONUS_ATTACK_SPEED_PERCENT_HGH1: abilityreallevelfield
declare ABILITY_RLF_BONUS_MOVE_SPEED_PERCENT_HGH2: abilityreallevelfield
declare ABILITY_RLF_BONUS_CRITICAL_HIT_PERCENT: abilityreallevelfield
declare ABILITY_RLF_BONUS_CRITICAL_DAMAGE_PERCENT: abilityreallevelfield
declare ABILITY_RLF_MANA_PER_SECOND_HGH6: abilityreallevelfield
declare ABILITY_RLF_BONUS_COOLDOWN_REDUCTION_PERCENT: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_UBR1: abilityreallevelfield
declare ABILITY_RLF_BONUS_DAMAGE_DURATION_UBR2: abilityreallevelfield
declare ABILITY_RLF_CHARGE_REGEN_TIME_UBR4: abilityreallevelfield
declare ABILITY_RLF_ALLY_MANA_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_ALLY_HEALING_PER_SECOND_ULA2: abilityreallevelfield
declare ABILITY_RLF_ALLY_SPELL_RESIST_PERCENT: abilityreallevelfield
declare ABILITY_RLF_ALLY_SPELL_AMP_PERCENT: abilityreallevelfield
declare ABILITY_RLF_ALLY_SPELL_CRIT_HIT_PERCENT: abilityreallevelfield
declare ABILITY_RLF_ALLY_MOVEMENT_SPEED_PERCENT: abilityreallevelfield
declare ABILITY_RLF_ENEMY_MANA_PER_SECOND: abilityreallevelfield
declare ABILITY_RLF_ENEMY_DAMAGE_PER_SECOND_ULA8: abilityreallevelfield
declare ABILITY_RLF_FLAT_MANA_GAIN: abilityreallevelfield
declare ABILITY_RLF_HEALING_RADIUS: abilityreallevelfield
declare ABILITY_RLF_FLAT_DAMAGE_UDB1: abilityreallevelfield
declare ABILITY_RLF_PERCENT_DAMAGE_UDB2: abilityreallevelfield
declare ABILITY_RLF_BONUS_ATTACK_SPEED_PER_ATTACK: abilityreallevelfield
declare ABILITY_RLF_CHARGE_REGEN_TIME_UWF2: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_UWF3: abilityreallevelfield
declare ABILITY_RLF_COOLDOWN_REDUCTION_ON_AUTO_ATTACK: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_ATTACK_SPEED_REDUCTION_DURATION_HERO: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BY_TARGET_MAX_HEALTH_DURATION_NORMAL: abilityreallevelfield
declare ABILITY_RLF_DAMAGE_BY_TARGET_MAX_HEALTH_DURATION_HERO: abilityreallevelfield
declare ABILITY_BLF_PERCENT_BONUS_HAB2: abilitybooleanlevelfield
declare ABILITY_BLF_USE_TELEPORT_CLUSTERING_HMT3: abilitybooleanlevelfield
declare ABILITY_BLF_NEVER_MISS_OCR5: abilitybooleanlevelfield
declare ABILITY_BLF_EXCLUDE_ITEM_DAMAGE: abilitybooleanlevelfield
declare ABILITY_BLF_BACKSTAB_DAMAGE: abilitybooleanlevelfield
declare ABILITY_BLF_INHERIT_UPGRADES_UAN3: abilitybooleanlevelfield
declare ABILITY_BLF_MANA_CONVERSION_AS_PERCENT: abilitybooleanlevelfield
declare ABILITY_BLF_LIFE_CONVERSION_AS_PERCENT: abilitybooleanlevelfield
declare ABILITY_BLF_LEAVE_TARGET_ALIVE: abilitybooleanlevelfield
declare ABILITY_BLF_PERCENT_BONUS_UAU3: abilitybooleanlevelfield
declare ABILITY_BLF_DAMAGE_IS_PERCENT_RECEIVED: abilitybooleanlevelfield
declare ABILITY_BLF_MELEE_BONUS: abilitybooleanlevelfield
declare ABILITY_BLF_RANGED_BONUS: abilitybooleanlevelfield
declare ABILITY_BLF_FLAT_BONUS: abilitybooleanlevelfield
declare ABILITY_BLF_NEVER_MISS_HBH5: abilitybooleanlevelfield
declare ABILITY_BLF_PERCENT_BONUS_HAD2: abilitybooleanlevelfield
declare ABILITY_BLF_CAN_DEACTIVATE: abilitybooleanlevelfield
declare ABILITY_BLF_RAISED_UNITS_ARE_INVULNERABLE: abilitybooleanlevelfield
declare ABILITY_BLF_PERCENTAGE_OAR2: abilitybooleanlevelfield
declare ABILITY_BLF_SUMMON_BUSY_UNITS: abilitybooleanlevelfield
declare ABILITY_BLF_CREATES_BLIGHT: abilitybooleanlevelfield
declare ABILITY_BLF_EXPLODES_ON_DEATH: abilitybooleanlevelfield
declare ABILITY_BLF_ALWAYS_AUTOCAST_FAE2: abilitybooleanlevelfield
declare ABILITY_BLF_REGENERATE_ONLY_AT_NIGHT: abilitybooleanlevelfield
declare ABILITY_BLF_SHOW_SELECT_UNIT_BUTTON: abilitybooleanlevelfield
declare ABILITY_BLF_SHOW_UNIT_INDICATOR: abilitybooleanlevelfield
declare ABILITY_BLF_CHARGE_OWNING_PLAYER: abilitybooleanlevelfield
declare ABILITY_BLF_PERCENTAGE_ARM2: abilitybooleanlevelfield
declare ABILITY_BLF_TARGET_IS_INVULNERABLE: abilitybooleanlevelfield
declare ABILITY_BLF_TARGET_IS_MAGIC_IMMUNE: abilitybooleanlevelfield
declare ABILITY_BLF_KILL_ON_CASTER_DEATH: abilitybooleanlevelfield
declare ABILITY_BLF_NO_TARGET_REQUIRED_REJ4: abilitybooleanlevelfield
declare ABILITY_BLF_ACCEPTS_GOLD: abilitybooleanlevelfield
declare ABILITY_BLF_ACCEPTS_LUMBER: abilitybooleanlevelfield
declare ABILITY_BLF_PREFER_HOSTILES_ROA5: abilitybooleanlevelfield
declare ABILITY_BLF_PREFER_FRIENDLIES_ROA6: abilitybooleanlevelfield
declare ABILITY_BLF_ROOTED_TURNING: abilitybooleanlevelfield
declare ABILITY_BLF_ALWAYS_AUTOCAST_SLO3: abilitybooleanlevelfield
declare ABILITY_BLF_HIDE_BUTTON: abilitybooleanlevelfield
declare ABILITY_BLF_USE_TELEPORT_CLUSTERING_ITP2: abilitybooleanlevelfield
declare ABILITY_BLF_IMMUNE_TO_MORPH_EFFECTS: abilitybooleanlevelfield
declare ABILITY_BLF_DOES_NOT_BLOCK_BUILDINGS: abilitybooleanlevelfield
declare ABILITY_BLF_AUTO_ACQUIRE_ATTACK_TARGETS: abilitybooleanlevelfield
declare ABILITY_BLF_IMMUNE_TO_MORPH_EFFECTS_GHO2: abilitybooleanlevelfield
declare ABILITY_BLF_DO_NOT_BLOCK_BUILDINGS: abilitybooleanlevelfield
declare ABILITY_BLF_INCLUDE_RANGED_DAMAGE: abilitybooleanlevelfield
declare ABILITY_BLF_INCLUDE_MELEE_DAMAGE: abilitybooleanlevelfield
declare ABILITY_BLF_MOVE_TO_PARTNER: abilitybooleanlevelfield
declare ABILITY_BLF_CAN_BE_DISPELLED: abilitybooleanlevelfield
declare ABILITY_BLF_IGNORE_FRIENDLY_BUFFS: abilitybooleanlevelfield
declare ABILITY_BLF_DROP_ITEMS_ON_DEATH: abilitybooleanlevelfield
declare ABILITY_BLF_CAN_USE_ITEMS: abilitybooleanlevelfield
declare ABILITY_BLF_CAN_GET_ITEMS: abilitybooleanlevelfield
declare ABILITY_BLF_CAN_DROP_ITEMS: abilitybooleanlevelfield
declare ABILITY_BLF_REPAIRS_ALLOWED: abilitybooleanlevelfield
declare ABILITY_BLF_CASTER_ONLY_SPLASH: abilitybooleanlevelfield
declare ABILITY_BLF_NO_TARGET_REQUIRED_IRL4: abilitybooleanlevelfield
declare ABILITY_BLF_DISPEL_ON_ATTACK: abilitybooleanlevelfield
declare ABILITY_BLF_AMOUNT_IS_RAW_VALUE: abilitybooleanlevelfield
declare ABILITY_BLF_SHARED_SPELL_COOLDOWN: abilitybooleanlevelfield
declare ABILITY_BLF_SLEEP_ONCE: abilitybooleanlevelfield
declare ABILITY_BLF_ALLOW_ON_ANY_PLAYER_SLOT: abilitybooleanlevelfield
declare ABILITY_BLF_DISABLE_OTHER_ABILITIES: abilitybooleanlevelfield
declare ABILITY_BLF_ALLOW_BOUNTY: abilitybooleanlevelfield
declare ABILITY_BLF_REMOVE_BUFFS_ON_ABILITY_START: abilitybooleanlevelfield
declare ABILITY_BLF_SILENCES_WHEN_ENSNARED: abilitybooleanlevelfield
declare ABILITY_BLF_REFRESH_COOLDOWN_ON_KILL_HSL3: abilitybooleanlevelfield
declare ABILITY_BLF_ENABLE_CHAIN_EXPLOSION: abilitybooleanlevelfield
declare ABILITY_BLF_DISPEL_MAGIC_BONUS_DAMAGE_TO_SUMMONS: abilitybooleanlevelfield
declare ABILITY_BLF_REMOVES_NEGATIVE_DEBUFFS: abilitybooleanlevelfield
declare ABILITY_BLF_REFRESH_COOLDOWN_ON_KILL_HHR7: abilitybooleanlevelfield
declare ABILITY_BLF_MAKES_UNITS_UNDYING: abilitybooleanlevelfield
declare ABILITY_SLF_ICON_NORMAL: abilitystringlevelfield
declare ABILITY_SLF_CASTER: abilitystringlevelfield
declare ABILITY_SLF_TARGET: abilitystringlevelfield
declare ABILITY_SLF_SPECIAL: abilitystringlevelfield
declare ABILITY_SLF_EFFECT: abilitystringlevelfield
declare ABILITY_SLF_AREA_EFFECT: abilitystringlevelfield
declare ABILITY_SLF_LIGHTNING_EFFECTS: abilitystringlevelfield
declare ABILITY_SLF_MISSILE_ART: abilitystringlevelfield
declare ABILITY_SLF_TOOLTIP_LEARN: abilitystringlevelfield
declare ABILITY_SLF_TOOLTIP_LEARN_EXTENDED: abilitystringlevelfield
declare ABILITY_SLF_TOOLTIP_NORMAL: abilitystringlevelfield
declare ABILITY_SLF_TOOLTIP_TURN_OFF: abilitystringlevelfield
declare ABILITY_SLF_TOOLTIP_NORMAL_EXTENDED: abilitystringlevelfield
declare ABILITY_SLF_TOOLTIP_TURN_OFF_EXTENDED: abilitystringlevelfield
declare ABILITY_SLF_NORMAL_FORM_UNIT_EME1: abilitystringlevelfield
declare ABILITY_SLF_SPAWNED_UNITS: abilitystringlevelfield
declare ABILITY_SLF_ABILITY_FOR_UNIT_CREATION: abilitystringlevelfield
declare ABILITY_SLF_NORMAL_FORM_UNIT_MIL1: abilitystringlevelfield
declare ABILITY_SLF_ALTERNATE_FORM_UNIT_MIL2: abilitystringlevelfield
declare ABILITY_SLF_BASE_ORDER_ID_ANS5: abilitystringlevelfield
declare ABILITY_SLF_MORPH_UNITS_GROUND: abilitystringlevelfield
declare ABILITY_SLF_MORPH_UNITS_AIR: abilitystringlevelfield
declare ABILITY_SLF_MORPH_UNITS_AMPHIBIOUS: abilitystringlevelfield
declare ABILITY_SLF_MORPH_UNITS_WATER: abilitystringlevelfield
declare ABILITY_SLF_UNIT_TYPE_ONE: abilitystringlevelfield
declare ABILITY_SLF_UNIT_TYPE_TWO: abilitystringlevelfield
declare ABILITY_SLF_UNIT_TYPE_SOD2: abilitystringlevelfield
declare ABILITY_SLF_SUMMON_1_UNIT_TYPE: abilitystringlevelfield
declare ABILITY_SLF_SUMMON_2_UNIT_TYPE: abilitystringlevelfield
declare ABILITY_SLF_RACE_TO_CONVERT: abilitystringlevelfield
declare ABILITY_SLF_PARTNER_UNIT_TYPE: abilitystringlevelfield
declare ABILITY_SLF_PARTNER_UNIT_TYPE_ONE: abilitystringlevelfield
declare ABILITY_SLF_PARTNER_UNIT_TYPE_TWO: abilitystringlevelfield
declare ABILITY_SLF_REQUIRED_UNIT_TYPE: abilitystringlevelfield
declare ABILITY_SLF_CONVERTED_UNIT_TYPE: abilitystringlevelfield
declare ABILITY_SLF_SPELL_LIST: abilitystringlevelfield
declare ABILITY_SLF_BASE_ORDER_ID_SPB5: abilitystringlevelfield
declare ABILITY_SLF_BASE_ORDER_ID_NCL6: abilitystringlevelfield
declare ABILITY_SLF_ABILITY_UPGRADE_1: abilitystringlevelfield
declare ABILITY_SLF_ABILITY_UPGRADE_2: abilitystringlevelfield
declare ABILITY_SLF_ABILITY_UPGRADE_3: abilitystringlevelfield
declare ABILITY_SLF_ABILITY_UPGRADE_4: abilitystringlevelfield
declare ABILITY_SLF_SPAWN_UNIT_ID_NSY2: abilitystringlevelfield
declare ITEM_IF_LEVEL: itemintegerfield
declare ITEM_IF_NUMBER_OF_CHARGES: itemintegerfield
declare ITEM_IF_COOLDOWN_GROUP: itemintegerfield
declare ITEM_IF_MAX_HIT_POINTS: itemintegerfield
declare ITEM_IF_HIT_POINTS: itemintegerfield
declare ITEM_IF_PRIORITY: itemintegerfield
declare ITEM_IF_ARMOR_TYPE: itemintegerfield
declare ITEM_IF_TINTING_COLOR_RED: itemintegerfield
declare ITEM_IF_TINTING_COLOR_GREEN: itemintegerfield
declare ITEM_IF_TINTING_COLOR_BLUE: itemintegerfield
declare ITEM_IF_TINTING_COLOR_ALPHA: itemintegerfield
declare ITEM_RF_SCALING_VALUE: itemrealfield
declare ITEM_BF_DROPPED_WHEN_CARRIER_DIES: itembooleanfield
declare ITEM_BF_CAN_BE_DROPPED: itembooleanfield
declare ITEM_BF_PERISHABLE: itembooleanfield
declare ITEM_BF_INCLUDE_AS_RANDOM_CHOICE: itembooleanfield
declare ITEM_BF_USE_AUTOMATICALLY_WHEN_ACQUIRED: itembooleanfield
declare ITEM_BF_CAN_BE_SOLD_TO_MERCHANTS: itembooleanfield
declare ITEM_BF_ACTIVELY_USED: itembooleanfield
declare ITEM_SF_MODEL_USED: itemstringfield
declare UNIT_IF_DEFENSE_TYPE: unitintegerfield
declare UNIT_IF_ARMOR_TYPE: unitintegerfield
declare UNIT_IF_LOOPING_FADE_IN_RATE: unitintegerfield
declare UNIT_IF_LOOPING_FADE_OUT_RATE: unitintegerfield
declare UNIT_IF_AGILITY: unitintegerfield
declare UNIT_IF_INTELLIGENCE: unitintegerfield
declare UNIT_IF_STRENGTH: unitintegerfield
declare UNIT_IF_AGILITY_PERMANENT: unitintegerfield
declare UNIT_IF_INTELLIGENCE_PERMANENT: unitintegerfield
declare UNIT_IF_STRENGTH_PERMANENT: unitintegerfield
declare UNIT_IF_AGILITY_WITH_BONUS: unitintegerfield
declare UNIT_IF_INTELLIGENCE_WITH_BONUS: unitintegerfield
declare UNIT_IF_STRENGTH_WITH_BONUS: unitintegerfield
declare UNIT_IF_GOLD_BOUNTY_AWARDED_NUMBER_OF_DICE: unitintegerfield
declare UNIT_IF_GOLD_BOUNTY_AWARDED_BASE: unitintegerfield
declare UNIT_IF_GOLD_BOUNTY_AWARDED_SIDES_PER_DIE: unitintegerfield
declare UNIT_IF_LUMBER_BOUNTY_AWARDED_NUMBER_OF_DICE: unitintegerfield
declare UNIT_IF_LUMBER_BOUNTY_AWARDED_BASE: unitintegerfield
declare UNIT_IF_LUMBER_BOUNTY_AWARDED_SIDES_PER_DIE: unitintegerfield
declare UNIT_IF_LEVEL: unitintegerfield
declare UNIT_IF_FORMATION_RANK: unitintegerfield
declare UNIT_IF_ORIENTATION_INTERPOLATION: unitintegerfield
declare UNIT_IF_ELEVATION_SAMPLE_POINTS: unitintegerfield
declare UNIT_IF_TINTING_COLOR_RED: unitintegerfield
declare UNIT_IF_TINTING_COLOR_GREEN: unitintegerfield
declare UNIT_IF_TINTING_COLOR_BLUE: unitintegerfield
declare UNIT_IF_TINTING_COLOR_ALPHA: unitintegerfield
declare UNIT_IF_MOVE_TYPE: unitintegerfield
declare UNIT_IF_TARGETED_AS: unitintegerfield
declare UNIT_IF_UNIT_CLASSIFICATION: unitintegerfield
declare UNIT_IF_HIT_POINTS_REGENERATION_TYPE: unitintegerfield
declare UNIT_IF_PLACEMENT_PREVENTED_BY: unitintegerfield
declare UNIT_IF_PRIMARY_ATTRIBUTE: unitintegerfield
declare UNIT_RF_STRENGTH_PER_LEVEL: unitrealfield
declare UNIT_RF_AGILITY_PER_LEVEL: unitrealfield
declare UNIT_RF_INTELLIGENCE_PER_LEVEL: unitrealfield
declare UNIT_RF_HIT_POINTS_REGENERATION_RATE: unitrealfield
declare UNIT_RF_MANA_REGENERATION: unitrealfield
declare UNIT_RF_DEATH_TIME: unitrealfield
declare UNIT_RF_FLY_HEIGHT: unitrealfield
declare UNIT_RF_FLY_MAX_HEIGHT: unitrealfield
declare UNIT_RF_TURN_RATE: unitrealfield
declare UNIT_RF_ELEVATION_SAMPLE_RADIUS: unitrealfield
declare UNIT_RF_FOG_OF_WAR_SAMPLE_RADIUS: unitrealfield
declare UNIT_RF_MAXIMUM_PITCH_ANGLE_DEGREES: unitrealfield
declare UNIT_RF_MAXIMUM_ROLL_ANGLE_DEGREES: unitrealfield
declare UNIT_RF_SCALING_VALUE: unitrealfield
declare UNIT_RF_ANIMATION_RUN_SPEED: unitrealfield
declare UNIT_RF_SELECTION_SCALE: unitrealfield
declare UNIT_RF_SELECTION_CIRCLE_HEIGHT: unitrealfield
declare UNIT_RF_SHADOW_IMAGE_HEIGHT: unitrealfield
declare UNIT_RF_SHADOW_IMAGE_WIDTH: unitrealfield
declare UNIT_RF_SHADOW_IMAGE_CENTER_X: unitrealfield
declare UNIT_RF_SHADOW_IMAGE_CENTER_Y: unitrealfield
declare UNIT_RF_ANIMATION_WALK_SPEED: unitrealfield
declare UNIT_RF_DEFENSE: unitrealfield
declare UNIT_RF_SIGHT_RADIUS: unitrealfield
declare UNIT_RF_PRIORITY: unitrealfield
declare UNIT_RF_SPEED: unitrealfield
declare UNIT_RF_OCCLUDER_HEIGHT: unitrealfield
declare UNIT_RF_HP: unitrealfield
declare UNIT_RF_MANA: unitrealfield
declare UNIT_RF_ACQUISITION_RANGE: unitrealfield
declare UNIT_RF_CAST_BACK_SWING: unitrealfield
declare UNIT_RF_CAST_POINT: unitrealfield
declare UNIT_RF_MINIMUM_ATTACK_RANGE: unitrealfield
declare UNIT_BF_RAISABLE: unitbooleanfield
declare UNIT_BF_DECAYABLE: unitbooleanfield
declare UNIT_BF_IS_A_BUILDING: unitbooleanfield
declare UNIT_BF_USE_EXTENDED_LINE_OF_SIGHT: unitbooleanfield
declare UNIT_BF_NEUTRAL_BUILDING_SHOWS_MINIMAP_ICON: unitbooleanfield
declare UNIT_BF_HERO_HIDE_HERO_INTERFACE_ICON: unitbooleanfield
declare UNIT_BF_HERO_HIDE_HERO_MINIMAP_DISPLAY: unitbooleanfield
declare UNIT_BF_HERO_HIDE_HERO_DEATH_MESSAGE: unitbooleanfield
declare UNIT_BF_HIDE_MINIMAP_DISPLAY: unitbooleanfield
declare UNIT_BF_SCALE_PROJECTILES: unitbooleanfield
declare UNIT_BF_SELECTION_CIRCLE_ON_WATER: unitbooleanfield
declare UNIT_BF_HAS_WATER_SHADOW: unitbooleanfield
declare UNIT_BF_SHOW_AIR_TO_GROUND: unitbooleanfield
declare UNIT_BF_FORCE_DISPLAY_HP: unitbooleanfield
declare UNIT_SF_NAME: unitstringfield
declare UNIT_SF_PROPER_NAMES: unitstringfield
declare UNIT_SF_GROUND_TEXTURE: unitstringfield
declare UNIT_SF_SHADOW_IMAGE_UNIT: unitstringfield
declare UNIT_WEAPON_IF_ATTACK_DAMAGE_NUMBER_OF_DICE: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_DAMAGE_BASE: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_DAMAGE_SIDES_PER_DIE: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_MAXIMUM_NUMBER_OF_TARGETS: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_ATTACK_TYPE: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_WEAPON_SOUND: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_AREA_OF_EFFECT_TARGETS: unitweaponintegerfield
declare UNIT_WEAPON_IF_ATTACK_TARGETS_ALLOWED: unitweaponintegerfield
declare UNIT_WEAPON_RF_ATTACK_BACKSWING_POINT: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_DAMAGE_POINT: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_BASE_COOLDOWN: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_DAMAGE_LOSS_FACTOR: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_DAMAGE_FACTOR_MEDIUM: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_DAMAGE_FACTOR_SMALL: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_DAMAGE_SPILL_DISTANCE: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_DAMAGE_SPILL_RADIUS: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_PROJECTILE_SPEED: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_PROJECTILE_ARC: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_AREA_OF_EFFECT_FULL_DAMAGE: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_AREA_OF_EFFECT_MEDIUM_DAMAGE: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_AREA_OF_EFFECT_SMALL_DAMAGE: unitweaponrealfield
declare UNIT_WEAPON_RF_ATTACK_RANGE: unitweaponrealfield
declare UNIT_WEAPON_BF_ATTACK_SHOW_UI: unitweaponbooleanfield
declare UNIT_WEAPON_BF_ATTACKS_ENABLED: unitweaponbooleanfield
declare UNIT_WEAPON_BF_ATTACK_PROJECTILE_HOMING_ENABLED: unitweaponbooleanfield
declare UNIT_WEAPON_SF_ATTACK_PROJECTILE_ART: unitweaponstringfield
declare MOVE_TYPE_UNKNOWN: movetype
declare MOVE_TYPE_FOOT: movetype
declare MOVE_TYPE_FLY: movetype
declare MOVE_TYPE_HORSE: movetype
declare MOVE_TYPE_HOVER: movetype
declare MOVE_TYPE_FLOAT: movetype
declare MOVE_TYPE_AMPHIBIOUS: movetype
declare MOVE_TYPE_UNBUILDABLE: movetype
declare TARGET_FLAG_NONE: targetflag
declare TARGET_FLAG_GROUND: targetflag
declare TARGET_FLAG_AIR: targetflag
declare TARGET_FLAG_STRUCTURE: targetflag
declare TARGET_FLAG_WARD: targetflag
declare TARGET_FLAG_ITEM: targetflag
declare TARGET_FLAG_TREE: targetflag
declare TARGET_FLAG_WALL: targetflag
declare TARGET_FLAG_DEBRIS: targetflag
declare TARGET_FLAG_DECORATION: targetflag
declare TARGET_FLAG_BRIDGE: targetflag
declare DEFENSE_TYPE_LIGHT: defensetype
declare DEFENSE_TYPE_MEDIUM: defensetype
declare DEFENSE_TYPE_LARGE: defensetype
declare DEFENSE_TYPE_FORT: defensetype
declare DEFENSE_TYPE_NORMAL: defensetype
declare DEFENSE_TYPE_HERO: defensetype
declare DEFENSE_TYPE_DIVINE: defensetype
declare DEFENSE_TYPE_NONE: defensetype
declare HERO_ATTRIBUTE_STR: heroattribute
declare HERO_ATTRIBUTE_INT: heroattribute
declare HERO_ATTRIBUTE_AGI: heroattribute
declare ARMOR_TYPE_WHOKNOWS: armortype
declare ARMOR_TYPE_FLESH: armortype
declare ARMOR_TYPE_METAL: armortype
declare ARMOR_TYPE_WOOD: armortype
declare ARMOR_TYPE_ETHREAL: armortype
declare ARMOR_TYPE_STONE: armortype
declare REGENERATION_TYPE_NONE: regentype
declare REGENERATION_TYPE_ALWAYS: regentype
declare REGENERATION_TYPE_BLIGHT: regentype
declare REGENERATION_TYPE_DAY: regentype
declare REGENERATION_TYPE_NIGHT: regentype
declare UNIT_CATEGORY_GIANT: unitcategory
declare UNIT_CATEGORY_UNDEAD: unitcategory
declare UNIT_CATEGORY_SUMMONED: unitcategory
declare UNIT_CATEGORY_MECHANICAL: unitcategory
declare UNIT_CATEGORY_PEON: unitcategory
declare UNIT_CATEGORY_SAPPER: unitcategory
declare UNIT_CATEGORY_TOWNHALL: unitcategory
declare UNIT_CATEGORY_ANCIENT: unitcategory
declare UNIT_CATEGORY_NEUTRAL: unitcategory
declare UNIT_CATEGORY_WARD: unitcategory
declare UNIT_CATEGORY_STANDON: unitcategory
declare UNIT_CATEGORY_TAUREN: unitcategory
declare PATHING_FLAG_UNWALKABLE: pathingflag
declare PATHING_FLAG_UNFLYABLE: pathingflag
declare PATHING_FLAG_UNBUILDABLE: pathingflag
declare PATHING_FLAG_UNPEONHARVEST: pathingflag
declare PATHING_FLAG_BLIGHTED: pathingflag
declare PATHING_FLAG_UNFLOATABLE: pathingflag
declare PATHING_FLAG_UNAMPHIBIOUS: pathingflag
declare PATHING_FLAG_UNITEMPLACABLE: pathingflag
declare function Deg2Rad(degrees: number): number
declare function Rad2Deg(radians: number): number
declare function Sin(radians: number): number
declare function Cos(radians: number): number
declare function Tan(radians: number): number
declare function Asin(y: number): number
declare function Acos(x: number): number
declare function Atan(x: number): number
declare function Atan2(y: number, x: number): number
declare function SquareRoot(x: number): number
declare function Pow(x: number, power: number): number
declare function MathRound(r: number): number
declare function I2R(i: number): number
declare function R2I(r: number): number
declare function I2S(i: number): string
declare function R2S(r: number): string
declare function R2SW(r: number, width: number, precision: number): string
declare function S2I(s: string): number
declare function S2R(s: string): number
declare function GetHandleId(h: handle?): number
declare function SubString(source: string, start: number, end_: number): string
declare function StringLength(s: string): number
declare function StringCase(source: string, upper: boolean): string
declare function StringHash(s: string): number
declare function GetLocalizedString(source: string): string
declare function GetLocalizedHotkey(source: string): number
declare function SetMapName(name: string): ()
declare function SetMapDescription(description: string): ()
declare function SetTeams(teamcount: number): ()
declare function SetPlayers(playercount: number): ()
declare function DefineStartLocation(whichStartLoc: number, x: number, y: number): ()
declare function DefineStartLocationLoc(whichStartLoc: number, whichLocation: location?): ()
declare function SetStartLocPrioCount(whichStartLoc: number, prioSlotCount: number): ()
declare function SetStartLocPrio(whichStartLoc: number, prioSlotIndex: number, otherStartLocIndex: number, priority: startlocprio?): ()
declare function GetStartLocPrioSlot(whichStartLoc: number, prioSlotIndex: number): number
declare function GetStartLocPrio(whichStartLoc: number, prioSlotIndex: number): startlocprio
declare function SetEnemyStartLocPrioCount(whichStartLoc: number, prioSlotCount: number): ()
declare function SetEnemyStartLocPrio(whichStartLoc: number, prioSlotIndex: number, otherStartLocIndex: number, priority: startlocprio?): ()
declare function SetGameTypeSupported(whichGameType: gametype?, value: boolean): ()
declare function SetMapFlag(whichMapFlag: mapflag?, value: boolean): ()
declare function SetGamePlacement(whichPlacementType: placement?): ()
declare function SetGameSpeed(whichspeed: gamespeed?): ()
declare function SetGameDifficulty(whichdifficulty: gamedifficulty?): ()
declare function SetResourceDensity(whichdensity: mapdensity?): ()
declare function SetCreatureDensity(whichdensity: mapdensity?): ()
declare function GetTeams(): number
declare function GetPlayers(): number
declare function IsGameTypeSupported(whichGameType: gametype?): boolean
declare function GetGameTypeSelected(): gametype
declare function IsMapFlagSet(whichMapFlag: mapflag?): boolean
declare function GetGamePlacement(): placement
declare function GetGameSpeed(): gamespeed
declare function GetGameDifficulty(): gamedifficulty
declare function GetResourceDensity(): mapdensity
declare function GetCreatureDensity(): mapdensity
declare function GetStartLocationX(whichStartLocation: number): number
declare function GetStartLocationY(whichStartLocation: number): number
declare function GetStartLocationLoc(whichStartLocation: number): location
declare function SetPlayerTeam(whichPlayer: player?, whichTeam: number): ()
declare function SetPlayerStartLocation(whichPlayer: player?, startLocIndex: number): ()
declare function ForcePlayerStartLocation(whichPlayer: player?, startLocIndex: number): ()
declare function SetPlayerColor(whichPlayer: player?, color: playercolor?): ()
declare function SetPlayerAlliance(sourcePlayer: player?, otherPlayer: player?, whichAllianceSetting: alliancetype?, value: boolean): ()
declare function SetPlayerTaxRate(sourcePlayer: player?, otherPlayer: player?, whichResource: playerstate?, rate: number): ()
declare function SetPlayerRacePreference(whichPlayer: player?, whichRacePreference: racepreference?): ()
declare function SetPlayerRaceSkin(whichPlayer: player?, whichRacePreference: racepreference?): ()
declare function SetPlayerRaceSelectable(whichPlayer: player?, value: boolean): ()
declare function SetPlayerController(whichPlayer: player?, controlType: mapcontrol?): ()
declare function SetPlayerName(whichPlayer: player?, name: string): ()
declare function SetPlayerOnScoreScreen(whichPlayer: player?, flag: boolean): ()
declare function GetPlayerTeam(whichPlayer: player?): number
declare function GetPlayerStartLocation(whichPlayer: player?): number
declare function GetPlayerColor(whichPlayer: player?): playercolor
declare function GetPlayerSelectable(whichPlayer: player?): boolean
declare function GetPlayerController(whichPlayer: player?): mapcontrol
declare function GetPlayerSlotState(whichPlayer: player?): playerslotstate
declare function GetPlayerTaxRate(sourcePlayer: player?, otherPlayer: player?, whichResource: playerstate?): number
declare function IsPlayerRacePrefSet(whichPlayer: player?, pref: racepreference?): boolean
declare function GetPlayerName(whichPlayer: player?): string
declare function CreateTimer(): timer
declare function DestroyTimer(whichTimer: timer?): ()
declare function TimerStart(whichTimer: timer?, timeout: number, periodic: boolean, handlerFunc: (() -> ())?): ()
declare function TimerGetElapsed(whichTimer: timer?): number
declare function TimerGetRemaining(whichTimer: timer?): number
declare function TimerGetTimeout(whichTimer: timer?): number
declare function PauseTimer(whichTimer: timer?): ()
declare function ResumeTimer(whichTimer: timer?): ()
declare function GetExpiredTimer(): timer
declare function CreateGroup(): group
declare function DestroyGroup(whichGroup: group?): ()
declare function GroupAddUnit(whichGroup: group?, whichUnit: unit?): boolean
declare function GroupRemoveUnit(whichGroup: group?, whichUnit: unit?): boolean
declare function BlzGroupAddGroupFast(whichGroup: group?, addGroup: group?): number
declare function BlzGroupRemoveGroupFast(whichGroup: group?, removeGroup: group?): number
declare function GroupClear(whichGroup: group?): ()
declare function BlzGroupGetSize(whichGroup: group?): number
declare function BlzGroupUnitAt(whichGroup: group?, index: number): unit
declare function GroupEnumUnitsOfType(whichGroup: group?, unitname: string, filter: boolexpr?): ()
declare function GroupEnumUnitsOfPlayer(whichGroup: group?, whichPlayer: player?, filter: boolexpr?): ()
declare function GroupEnumUnitsOfTypeCounted(whichGroup: group?, unitname: string, filter: boolexpr?, countLimit: number): ()
declare function GroupEnumUnitsInRect(whichGroup: group?, r: rect?, filter: boolexpr?): ()
declare function GroupEnumUnitsInRectCounted(whichGroup: group?, r: rect?, filter: boolexpr?, countLimit: number): ()
declare function GroupEnumUnitsInRange(whichGroup: group?, x: number, y: number, radius: number, filter: boolexpr?): ()
declare function GroupEnumUnitsInRangeOfLoc(whichGroup: group?, whichLocation: location?, radius: number, filter: boolexpr?): ()
declare function GroupEnumUnitsInRangeCounted(whichGroup: group?, x: number, y: number, radius: number, filter: boolexpr?, countLimit: number): ()
declare function GroupEnumUnitsInRangeOfLocCounted(whichGroup: group?, whichLocation: location?, radius: number, filter: boolexpr?, countLimit: number): ()
declare function GroupEnumUnitsSelected(whichGroup: group?, whichPlayer: player?, filter: boolexpr?): ()
declare function GroupImmediateOrder(whichGroup: group?, order: string): boolean
declare function GroupImmediateOrderById(whichGroup: group?, order: number): boolean
declare function GroupPointOrder(whichGroup: group?, order: string, x: number, y: number): boolean
declare function GroupPointOrderLoc(whichGroup: group?, order: string, whichLocation: location?): boolean
declare function GroupPointOrderById(whichGroup: group?, order: number, x: number, y: number): boolean
declare function GroupPointOrderByIdLoc(whichGroup: group?, order: number, whichLocation: location?): boolean
declare function GroupTargetOrder(whichGroup: group?, order: string, targetWidget: widget?): boolean
declare function GroupTargetOrderById(whichGroup: group?, order: number, targetWidget: widget?): boolean
declare function ForGroup(whichGroup: group?, callback: (() -> ())?): ()
declare function FirstOfGroup(whichGroup: group?): unit
declare function CreateForce(): force
declare function DestroyForce(whichForce: force?): ()
declare function ForceAddPlayer(whichForce: force?, whichPlayer: player?): ()
declare function ForceRemovePlayer(whichForce: force?, whichPlayer: player?): ()
declare function BlzForceHasPlayer(whichForce: force?, whichPlayer: player?): boolean
declare function ForceClear(whichForce: force?): ()
declare function ForceEnumPlayers(whichForce: force?, filter: boolexpr?): ()
declare function ForceEnumPlayersCounted(whichForce: force?, filter: boolexpr?, countLimit: number): ()
declare function ForceEnumAllies(whichForce: force?, whichPlayer: player?, filter: boolexpr?): ()
declare function ForceEnumEnemies(whichForce: force?, whichPlayer: player?, filter: boolexpr?): ()
declare function ForForce(whichForce: force?, callback: (() -> ())?): ()
declare function Rect(minx: number, miny: number, maxx: number, maxy: number): rect
declare function RectFromLoc(min: location?, max: location?): rect
declare function RemoveRect(whichRect: rect?): ()
declare function SetRect(whichRect: rect?, minx: number, miny: number, maxx: number, maxy: number): ()
declare function SetRectFromLoc(whichRect: rect?, min: location?, max: location?): ()
declare function MoveRectTo(whichRect: rect?, newCenterX: number, newCenterY: number): ()
declare function MoveRectToLoc(whichRect: rect?, newCenterLoc: location?): ()
declare function GetRectCenterX(whichRect: rect?): number
declare function GetRectCenterY(whichRect: rect?): number
declare function GetRectMinX(whichRect: rect?): number
declare function GetRectMinY(whichRect: rect?): number
declare function GetRectMaxX(whichRect: rect?): number
declare function GetRectMaxY(whichRect: rect?): number
declare function CreateRegion(): region
declare function RemoveRegion(whichRegion: region?): ()
declare function RegionAddRect(whichRegion: region?, r: rect?): ()
declare function RegionClearRect(whichRegion: region?, r: rect?): ()
declare function RegionAddCell(whichRegion: region?, x: number, y: number): ()
declare function RegionAddCellAtLoc(whichRegion: region?, whichLocation: location?): ()
declare function RegionClearCell(whichRegion: region?, x: number, y: number): ()
declare function RegionClearCellAtLoc(whichRegion: region?, whichLocation: location?): ()
declare function Location(x: number, y: number): location
declare function RemoveLocation(whichLocation: location?): ()
declare function MoveLocation(whichLocation: location?, newX: number, newY: number): ()
declare function GetLocationX(whichLocation: location?): number
declare function GetLocationY(whichLocation: location?): number
declare function GetLocationZ(whichLocation: location?): number
declare function IsUnitInRegion(whichRegion: region?, whichUnit: unit?): boolean
declare function IsPointInRegion(whichRegion: region?, x: number, y: number): boolean
declare function IsLocationInRegion(whichRegion: region?, whichLocation: location?): boolean
declare function GetWorldBounds(): rect
declare function CreateTrigger(): trigger
declare function DestroyTrigger(whichTrigger: trigger?): ()
declare function ResetTrigger(whichTrigger: trigger?): ()
declare function EnableTrigger(whichTrigger: trigger?): ()
declare function DisableTrigger(whichTrigger: trigger?): ()
declare function IsTriggerEnabled(whichTrigger: trigger?): boolean
declare function TriggerWaitOnSleeps(whichTrigger: trigger?, flag: boolean): ()
declare function IsTriggerWaitOnSleeps(whichTrigger: trigger?): boolean
declare function GetFilterUnit(): unit
declare function GetEnumUnit(): unit
declare function GetFilterDestructable(): destructable
declare function GetEnumDestructable(): destructable
declare function GetFilterItem(): item
declare function GetEnumItem(): item
declare function ParseTags(taggedString: string): string
declare function GetFilterPlayer(): player
declare function GetEnumPlayer(): player
declare function GetTriggeringTrigger(): trigger
declare function GetTriggerEventId(): eventid
declare function GetTriggerEvalCount(whichTrigger: trigger?): number
declare function GetTriggerExecCount(whichTrigger: trigger?): number
declare function ExecuteFunc(funcName: string): ()
declare function And(operandA: boolexpr?, operandB: boolexpr?): boolexpr
declare function Or(operandA: boolexpr?, operandB: boolexpr?): boolexpr
declare function Not(operand: boolexpr?): boolexpr
declare function Condition(func: (() -> ())?): conditionfunc
declare function DestroyCondition(c: conditionfunc?): ()
declare function Filter(func: (() -> ())?): filterfunc
declare function DestroyFilter(f: filterfunc?): ()
declare function DestroyBoolExpr(e: boolexpr?): ()
declare function TriggerRegisterVariableEvent(whichTrigger: trigger?, varName: string, opcode: limitop?, limitval: number): event
declare function TriggerRegisterTimerEvent(whichTrigger: trigger?, timeout: number, periodic: boolean): event
declare function TriggerRegisterTimerExpireEvent(whichTrigger: trigger?, t: timer?): event
declare function TriggerRegisterGameStateEvent(whichTrigger: trigger?, whichState: gamestate?, opcode: limitop?, limitval: number): event
declare function TriggerRegisterDialogEvent(whichTrigger: trigger?, whichDialog: dialog?): event
declare function TriggerRegisterDialogButtonEvent(whichTrigger: trigger?, whichButton: button?): event
declare function GetEventGameState(): gamestate
declare function TriggerRegisterGameEvent(whichTrigger: trigger?, whichGameEvent: gameevent?): event
declare function GetWinningPlayer(): player
declare function TriggerRegisterEnterRegion(whichTrigger: trigger?, whichRegion: region?, filter: boolexpr?): event
declare function GetTriggeringRegion(): region
declare function GetEnteringUnit(): unit
declare function TriggerRegisterLeaveRegion(whichTrigger: trigger?, whichRegion: region?, filter: boolexpr?): event
declare function GetLeavingUnit(): unit
declare function TriggerRegisterTrackableHitEvent(whichTrigger: trigger?, t: trackable?): event
declare function TriggerRegisterTrackableTrackEvent(whichTrigger: trigger?, t: trackable?): event
declare function TriggerRegisterCommandEvent(whichTrigger: trigger?, whichAbility: number, order: string): event
declare function TriggerRegisterUpgradeCommandEvent(whichTrigger: trigger?, whichUpgrade: number): event
declare function GetTriggeringTrackable(): trackable
declare function GetClickedButton(): button
declare function GetClickedDialog(): dialog
declare function GetTournamentFinishSoonTimeRemaining(): number
declare function GetTournamentFinishNowRule(): number
declare function GetTournamentFinishNowPlayer(): player
declare function GetTournamentScore(whichPlayer: player?): number
declare function GetSaveBasicFilename(): string
declare function TriggerRegisterPlayerEvent(whichTrigger: trigger?, whichPlayer: player?, whichPlayerEvent: playerevent?): event
declare function GetTriggerPlayer(): player
declare function TriggerRegisterPlayerUnitEvent(whichTrigger: trigger?, whichPlayer: player?, whichPlayerUnitEvent: playerunitevent?, filter: boolexpr?): event
declare function GetLevelingUnit(): unit
declare function GetLearningUnit(): unit
declare function GetLearnedSkill(): number
declare function GetLearnedSkillLevel(): number
declare function GetRevivableUnit(): unit
declare function GetRevivingUnit(): unit
declare function GetAttacker(): unit
declare function GetRescuer(): unit
declare function GetDyingUnit(): unit
declare function GetKillingUnit(): unit
declare function GetDecayingUnit(): unit
declare function GetConstructingStructure(): unit
declare function GetCancelledStructure(): unit
declare function GetConstructedStructure(): unit
declare function GetResearchingUnit(): unit
declare function GetResearched(): number
declare function GetTrainedUnitType(): number
declare function GetTrainedUnit(): unit
declare function GetDetectedUnit(): unit
declare function GetSummoningUnit(): unit
declare function GetSummonedUnit(): unit
declare function GetTransportUnit(): unit
declare function GetLoadedUnit(): unit
declare function GetSellingUnit(): unit
declare function GetSoldUnit(): unit
declare function GetBuyingUnit(): unit
declare function GetSoldItem(): item
declare function GetChangingUnit(): unit
declare function GetChangingUnitPrevOwner(): player
declare function GetManipulatingUnit(): unit
declare function GetManipulatedItem(): item
declare function GetEquippedItem(): item
declare function BlzGetEquippedItem(): item
declare function GetUnequippedItem(): item
declare function BlzGetUnequippedItem(): item
declare function BlzGetAbsorbingItem(): item
declare function BlzGetManipulatedItemWasAbsorbed(): boolean
declare function BlzGetStackingItemSource(): item
declare function BlzGetStackingItemTarget(): item
declare function BlzGetStackingItemTargetPreviousCharges(): number
declare function GetOrderedUnit(): unit
declare function GetIssuedOrderId(): number
declare function GetOrderPointX(): number
declare function GetOrderPointY(): number
declare function GetOrderPointLoc(): location
declare function GetOrderTarget(): widget
declare function GetOrderTargetDestructable(): destructable
declare function GetOrderTargetItem(): item
declare function GetOrderTargetUnit(): unit
declare function GetSpellAbilityUnit(): unit
declare function GetSpellAbilityId(): number
declare function GetSpellAbility(): ability
declare function GetSpellTargetLoc(): location
declare function GetSpellTargetX(): number
declare function GetSpellTargetY(): number
declare function GetSpellTargetDestructable(): destructable
declare function GetSpellTargetItem(): item
declare function GetSpellTargetUnit(): unit
declare function TriggerRegisterPlayerAllianceChange(whichTrigger: trigger?, whichPlayer: player?, whichAlliance: alliancetype?): event
declare function TriggerRegisterPlayerStateEvent(whichTrigger: trigger?, whichPlayer: player?, whichState: playerstate?, opcode: limitop?, limitval: number): event
declare function GetEventPlayerState(): playerstate
declare function TriggerRegisterPlayerChatEvent(whichTrigger: trigger?, whichPlayer: player?, chatMessageToDetect: string, exactMatchOnly: boolean): event
declare function GetEventPlayerChatString(): string
declare function GetEventPlayerChatStringMatched(): string
declare function TriggerRegisterDeathEvent(whichTrigger: trigger?, whichWidget: widget?): event
declare function GetTriggerUnit(): unit
declare function TriggerRegisterUnitStateEvent(whichTrigger: trigger?, whichUnit: unit?, whichState: unitstate?, opcode: limitop?, limitval: number): event
declare function GetEventUnitState(): unitstate
declare function TriggerRegisterUnitEvent(whichTrigger: trigger?, whichUnit: unit?, whichEvent: unitevent?): event
declare function GetEventDamage(): number
declare function GetEventDamageSource(): unit
declare function GetEventDetectingPlayer(): player
declare function TriggerRegisterFilterUnitEvent(whichTrigger: trigger?, whichUnit: unit?, whichEvent: unitevent?, filter: boolexpr?): event
declare function GetEventTargetUnit(): unit
declare function TriggerRegisterUnitInRange(whichTrigger: trigger?, whichUnit: unit?, range: number, filter: boolexpr?): event
declare function TriggerAddCondition(whichTrigger: trigger?, condition: boolexpr?): triggercondition
declare function TriggerRemoveCondition(whichTrigger: trigger?, whichCondition: triggercondition?): ()
declare function TriggerClearConditions(whichTrigger: trigger?): ()
declare function TriggerAddAction(whichTrigger: trigger?, actionFunc: (() -> ())?): triggeraction
declare function TriggerRemoveAction(whichTrigger: trigger?, whichAction: triggeraction?): ()
declare function TriggerClearActions(whichTrigger: trigger?): ()
declare function TriggerSleepAction(timeout: number): ()
declare function TriggerWaitForSound(s: sound?, offset: number): ()
declare function TriggerEvaluate(whichTrigger: trigger?): boolean
declare function TriggerExecute(whichTrigger: trigger?): ()
declare function TriggerExecuteWait(whichTrigger: trigger?): ()
declare function TriggerSyncStart(): ()
declare function TriggerSyncReady(): ()
declare function BlzTriggerIsRunning(whichTrigger: trigger?): boolean
declare function BlzTriggerInterrupt(whichTrigger: trigger?): ()
declare function GetWidgetLife(whichWidget: widget?): number
declare function SetWidgetLife(whichWidget: widget?, newLife: number): ()
declare function GetWidgetX(whichWidget: widget?): number
declare function GetWidgetY(whichWidget: widget?): number
declare function GetTriggerWidget(): widget
declare function CreateDestructable(objectid: number, x: number, y: number, face: number, scale: number, variation: number): destructable
declare function CreateDestructableZ(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number): destructable
declare function CreateDeadDestructable(objectid: number, x: number, y: number, face: number, scale: number, variation: number): destructable
declare function CreateDeadDestructableZ(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number): destructable
declare function RemoveDestructable(d: destructable?): ()
declare function KillDestructable(d: destructable?): ()
declare function SetDestructableInvulnerable(d: destructable?, flag: boolean): ()
declare function IsDestructableInvulnerable(d: destructable?): boolean
declare function EnumDestructablesInRect(r: rect?, filter: boolexpr?, actionFunc: (() -> ())?): ()
declare function GetDestructableTypeId(d: destructable?): number
declare function GetDestructableX(d: destructable?): number
declare function GetDestructableY(d: destructable?): number
declare function SetDestructableLife(d: destructable?, life: number): ()
declare function GetDestructableLife(d: destructable?): number
declare function SetDestructableMaxLife(d: destructable?, max: number): ()
declare function GetDestructableMaxLife(d: destructable?): number
declare function DestructableRestoreLife(d: destructable?, life: number, birth: boolean): ()
declare function QueueDestructableAnimation(d: destructable?, whichAnimation: string): ()
declare function SetDestructableAnimation(d: destructable?, whichAnimation: string): ()
declare function SetDestructableAnimationSpeed(d: destructable?, speedFactor: number): ()
declare function SetDestructableColor(d: destructable?, color: playercolor?): ()
declare function ShowDestructable(d: destructable?, flag: boolean): ()
declare function GetDestructableOccluderHeight(d: destructable?): number
declare function SetDestructableOccluderHeight(d: destructable?, height: number): ()
declare function GetDestructableName(d: destructable?): string
declare function GetTriggerDestructable(): destructable
declare function CreateItem(itemid: number, x: number, y: number): item
declare function RemoveItem(whichItem: item?): ()
declare function GetItemPlayer(whichItem: item?): player
declare function GetItemTypeId(i: item?): number
declare function GetItemX(i: item?): number
declare function GetItemY(i: item?): number
declare function SetItemPosition(i: item?, x: number, y: number): ()
declare function SetItemColor(whichItem: item?, whichColor: playercolor?): ()
declare function BlzSetItemColor(whichItem: item?, whichColor: playercolor?): ()
declare function SetItemDropOnDeath(whichItem: item?, flag: boolean): ()
declare function SetItemDroppable(i: item?, flag: boolean): ()
declare function SetItemPawnable(i: item?, flag: boolean): ()
declare function SetItemPlayer(whichItem: item?, whichPlayer: player?, changeColor: boolean): ()
declare function SetItemInvulnerable(whichItem: item?, flag: boolean): ()
declare function IsItemInvulnerable(whichItem: item?): boolean
declare function IsItemEquipped(whichItem: item?): boolean
declare function IsItemInBag(whichItem: item?): boolean
declare function BlzIsItemEquipped(whichItem: item?): boolean
declare function BlzIsItemInBag(whichItem: item?): boolean
declare function SetItemVisible(whichItem: item?, show: boolean): ()
declare function IsItemVisible(whichItem: item?): boolean
declare function IsItemOwned(whichItem: item?): boolean
declare function IsItemPowerup(whichItem: item?): boolean
declare function IsItemSellable(whichItem: item?): boolean
declare function IsItemPawnable(whichItem: item?): boolean
declare function IsItemIdPowerup(itemId: number): boolean
declare function IsItemIdSellable(itemId: number): boolean
declare function IsItemIdPawnable(itemId: number): boolean
declare function EnumItemsInRect(r: rect?, filter: boolexpr?, actionFunc: (() -> ())?): ()
declare function GetItemLevel(whichItem: item?): number
declare function GetItemType(whichItem: item?): itemtype
declare function SetItemDropID(whichItem: item?, unitId: number): ()
declare function GetItemName(whichItem: item?): string
declare function GetItemCharges(whichItem: item?): number
declare function SetItemCharges(whichItem: item?, charges: number): ()
declare function GetItemUserData(whichItem: item?): number
declare function SetItemUserData(whichItem: item?, data: number): ()
declare function GetItemEquipmentType(whichItem: item?): equipmentType
declare function GetItemTag(whichItem: item?): itemTag
declare function BlzGetItemEquipmentType(whichItem: item?): equipmentType
declare function BlzGetItemTag(whichItem: item?): itemTag
declare function CreateUnit(id: player?, unitid: number, x: number, y: number, face: number): unit
declare function CreateUnitByName(whichPlayer: player?, unitname: string, x: number, y: number, face: number): unit
declare function CreateUnitAtLoc(id: player?, unitid: number, whichLocation: location?, face: number): unit
declare function CreateUnitAtLocByName(id: player?, unitname: string, whichLocation: location?, face: number): unit
declare function CreateCorpse(whichPlayer: player?, unitid: number, x: number, y: number, face: number): unit
declare function KillUnit(whichUnit: unit?): ()
declare function RemoveUnit(whichUnit: unit?): ()
declare function ShowUnit(whichUnit: unit?, show: boolean): ()
declare function SetUnitState(whichUnit: unit?, whichUnitState: unitstate?, newVal: number): ()
declare function SetUnitX(whichUnit: unit?, newX: number): ()
declare function SetUnitY(whichUnit: unit?, newY: number): ()
declare function SetUnitPosition(whichUnit: unit?, newX: number, newY: number): ()
declare function SetUnitPositionLoc(whichUnit: unit?, whichLocation: location?): ()
declare function SetUnitFacing(whichUnit: unit?, facingAngle: number): ()
declare function SetUnitFacingTimed(whichUnit: unit?, facingAngle: number, duration: number): ()
declare function SetUnitMoveSpeed(whichUnit: unit?, newSpeed: number): ()
declare function SetUnitFlyHeight(whichUnit: unit?, newHeight: number, rate: number): ()
declare function SetUnitTurnSpeed(whichUnit: unit?, newTurnSpeed: number): ()
declare function SetUnitPropWindow(whichUnit: unit?, newPropWindowAngle: number): ()
declare function SetUnitAcquireRange(whichUnit: unit?, newAcquireRange: number): ()
declare function SetUnitCreepGuard(whichUnit: unit?, creepGuard: boolean): ()
declare function GetUnitAcquireRange(whichUnit: unit?): number
declare function GetUnitTurnSpeed(whichUnit: unit?): number
declare function GetUnitPropWindow(whichUnit: unit?): number
declare function GetUnitFlyHeight(whichUnit: unit?): number
declare function GetUnitDefaultAcquireRange(whichUnit: unit?): number
declare function GetUnitDefaultTurnSpeed(whichUnit: unit?): number
declare function GetUnitDefaultPropWindow(whichUnit: unit?): number
declare function GetUnitDefaultFlyHeight(whichUnit: unit?): number
declare function SetUnitOwner(whichUnit: unit?, whichPlayer: player?, changeColor: boolean): ()
declare function SetUnitColor(whichUnit: unit?, whichColor: playercolor?): ()
declare function SetUnitScale(whichUnit: unit?, scaleX: number, scaleY: number, scaleZ: number): ()
declare function SetUnitTimeScale(whichUnit: unit?, timeScale: number): ()
declare function SetUnitBlendTime(whichUnit: unit?, blendTime: number): ()
declare function SetUnitVertexColor(whichUnit: unit?, red: number, green: number, blue: number, alpha: number): ()
declare function QueueUnitAnimation(whichUnit: unit?, whichAnimation: string): ()
declare function SetUnitAnimation(whichUnit: unit?, whichAnimation: string): ()
declare function SetUnitAnimationByIndex(whichUnit: unit?, whichAnimation: number): ()
declare function SetUnitAnimationWithRarity(whichUnit: unit?, whichAnimation: string, rarity: raritycontrol?): ()
declare function AddUnitAnimationProperties(whichUnit: unit?, animProperties: string, add: boolean): ()
declare function AllowHeroGlowOnUnit(whichUnit: unit?): ()
declare function DisallowHeroGlowOnUnit(whichUnit: unit?): ()
declare function HeroGlowIsAllowedOnUnit(whichUnit: unit?): boolean
declare function BlzGetUnitAnimationDuration(whichUnit: unit?, whichAnimation: string): number
declare function BlzGetUnitAnimationDurationByIndex(whichUnit: unit?, index: number): number
declare function SetUnitLookAt(whichUnit: unit?, whichBone: string, lookAtTarget: unit?, offsetX: number, offsetY: number, offsetZ: number): ()
declare function ResetUnitLookAt(whichUnit: unit?): ()
declare function SetUnitRescuable(whichUnit: unit?, byWhichPlayer: player?, flag: boolean): ()
declare function SetUnitRescueRange(whichUnit: unit?, range: number): ()
declare function SetHeroStr(whichHero: unit?, newStr: number, permanent: boolean): ()
declare function SetHeroAgi(whichHero: unit?, newAgi: number, permanent: boolean): ()
declare function SetHeroInt(whichHero: unit?, newInt: number, permanent: boolean): ()
declare function GetHeroStr(whichHero: unit?, includeBonuses: boolean): number
declare function GetHeroAgi(whichHero: unit?, includeBonuses: boolean): number
declare function GetHeroInt(whichHero: unit?, includeBonuses: boolean): number
declare function UnitStripHeroLevel(whichHero: unit?, howManyLevels: number): boolean
declare function GetHeroXP(whichHero: unit?): number
declare function SetHeroXP(whichHero: unit?, newXpVal: number, showEyeCandy: boolean): ()
declare function GetHeroSkillPoints(whichHero: unit?): number
declare function UnitModifySkillPoints(whichHero: unit?, skillPointDelta: number): boolean
declare function AddHeroXP(whichHero: unit?, xpToAdd: number, showEyeCandy: boolean): ()
declare function SetHeroLevel(whichHero: unit?, level: number, showEyeCandy: boolean): ()
declare function GetHeroLevel(whichHero: unit?): number
declare function GetUnitLevel(whichUnit: unit?): number
declare function GetHeroProperName(whichHero: unit?): string
declare function SuspendHeroXP(whichHero: unit?, flag: boolean): ()
declare function IsSuspendedXP(whichHero: unit?): boolean
declare function SelectHeroSkill(whichHero: unit?, abilcode: number): ()
declare function GetUnitAbilityLevel(whichUnit: unit?, abilcode: number): number
declare function DecUnitAbilityLevel(whichUnit: unit?, abilcode: number): number
declare function IncUnitAbilityLevel(whichUnit: unit?, abilcode: number): number
declare function SetUnitAbilityLevel(whichUnit: unit?, abilcode: number, level: number): number
declare function ReviveHero(whichHero: unit?, x: number, y: number, doEyecandy: boolean): boolean
declare function ReviveHeroLoc(whichHero: unit?, loc: location?, doEyecandy: boolean): boolean
declare function SetUnitExploded(whichUnit: unit?, exploded: boolean): ()
declare function SetUnitInvulnerable(whichUnit: unit?, flag: boolean): ()
declare function PauseUnit(whichUnit: unit?, flag: boolean): ()
declare function IsUnitPaused(whichHero: unit?): boolean
declare function SetUnitPathing(whichUnit: unit?, flag: boolean): ()
declare function ClearSelection(): ()
declare function SelectUnit(whichUnit: unit?, flag: boolean): ()
declare function GetUnitPointValue(whichUnit: unit?): number
declare function GetUnitPointValueByType(unitType: number): number
declare function UnitAddItem(whichUnit: unit?, whichItem: item?): boolean
declare function UnitEquipItem(whichUnit: unit?, whichItem: item?): boolean
declare function BlzUnitEquipItem(whichUnit: unit?, whichItem: item?): boolean
declare function UnitAddItemById(whichUnit: unit?, itemId: number): item
declare function UnitAddItemToSlotById(whichUnit: unit?, itemId: number, itemSlot: number): boolean
declare function UnitRemoveItem(whichUnit: unit?, whichItem: item?): ()
declare function UnitRemoveItemFromSlot(whichUnit: unit?, itemSlot: number): item
declare function UnitUnequipItem(whichUnit: unit?, whichItem: item?): ()
declare function BlzUnitUnequipItem(whichUnit: unit?, whichItem: item?): ()
declare function UnitUnequipItemFromSlot(whichUnit: unit?, slot: loadoutslot?): item
declare function BlzUnitUnequipItemFromSlot(whichUnit: unit?, slot: loadoutslot?): item
declare function UnitHasItem(whichUnit: unit?, whichItem: item?): boolean
declare function UnitHasItemBagged(whichUnit: unit?, whichItem: item?): boolean
declare function BlzUnitHasItemBagged(whichUnit: unit?, whichItem: item?): boolean
declare function UnitItemInSlot(whichUnit: unit?, itemSlot: number): item
declare function UnitInventorySize(whichUnit: unit?): number
declare function UnitExtendedInventorySize(whichUnit: unit?): number
declare function BlzUnitExtendedInventorySize(whichUnit: unit?): number
declare function UnitItemInBagSlot(whichUnit: unit?, itemSlot: number): item
declare function UnitItemInEquipmentSlot(whichUnit: unit?, itemSlot: loadoutslot?): item
declare function UnitHasItemEquipped(whichUnit: unit?, whichItem: item?): boolean
declare function UnitHasLoadoutSlotEmpty(whichUnit: unit?, itemSlot: loadoutslot?): boolean
declare function UnitHasAnyItemEquiped(whichUnit: unit?): boolean
declare function UnitHasItemEquipmentOfType(whichUnit: unit?, equipmentId: equipmentType?): boolean
declare function UnitCanEquipItemOfEquipmentType(whichUnit: unit?, equipmentId: equipmentType?): boolean
declare function BlzUnitItemInBagSlot(whichUnit: unit?, itemSlot: number): item
declare function BlzUnitItemInEquipmentSlot(whichUnit: unit?, itemSlot: loadoutslot?): item
declare function BlzUnitHasItemEquipped(whichUnit: unit?, whichItem: item?): boolean
declare function BlzUnitHasLoadoutSlotEmpty(whichUnit: unit?, itemSlot: loadoutslot?): boolean
declare function BlzUnitHasAnyItemEquipped(whichUnit: unit?): boolean
declare function BlzUnitHasItemEquipmentOfType(whichUnit: unit?, equipmentId: equipmentType?): boolean
declare function BlzUnitCanEquipItemOfEquipmentType(whichUnit: unit?, equipmentId: equipmentType?): boolean
declare function UnitDropItemPoint(whichUnit: unit?, whichItem: item?, x: number, y: number): boolean
declare function UnitDropItemSlot(whichUnit: unit?, whichItem: item?, slot: number): boolean
declare function UnitDropItemTarget(whichUnit: unit?, whichItem: item?, target: widget?): boolean
declare function UnitUseItem(whichUnit: unit?, whichItem: item?): boolean
declare function UnitUseItemPoint(whichUnit: unit?, whichItem: item?, x: number, y: number): boolean
declare function UnitUseItemTarget(whichUnit: unit?, whichItem: item?, target: widget?): boolean
declare function GetUnitX(whichUnit: unit?): number
declare function GetUnitY(whichUnit: unit?): number
declare function GetUnitLoc(whichUnit: unit?): location
declare function GetUnitFacing(whichUnit: unit?): number
declare function GetUnitMoveSpeed(whichUnit: unit?): number
declare function GetUnitDefaultMoveSpeed(whichUnit: unit?): number
declare function GetUnitState(whichUnit: unit?, whichUnitState: unitstate?): number
declare function GetOwningPlayer(whichUnit: unit?): player
declare function GetUnitTypeId(whichUnit: unit?): number
declare function GetUnitRace(whichUnit: unit?): race
declare function GetUnitName(whichUnit: unit?): string
declare function GetUnitFoodUsed(whichUnit: unit?): number
declare function GetUnitFoodMade(whichUnit: unit?): number
declare function GetFoodMade(unitId: number): number
declare function GetFoodUsed(unitId: number): number
declare function SetUnitUseFood(whichUnit: unit?, useFood: boolean): ()
declare function GetUnitRallyPoint(whichUnit: unit?): location
declare function GetUnitRallyUnit(whichUnit: unit?): unit
declare function GetUnitRallyDestructable(whichUnit: unit?): destructable
declare function IsUnitInGroup(whichUnit: unit?, whichGroup: group?): boolean
declare function IsUnitInForce(whichUnit: unit?, whichForce: force?): boolean
declare function IsUnitOwnedByPlayer(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitAlly(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitEnemy(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitVisible(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitDetected(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitInvisible(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitFogged(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitMasked(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitSelected(whichUnit: unit?, whichPlayer: player?): boolean
declare function IsUnitRace(whichUnit: unit?, whichRace: race?): boolean
declare function IsUnitType(whichUnit: unit?, whichUnitType: unittype?): boolean
declare function IsUnit(whichUnit: unit?, whichSpecifiedUnit: unit?): boolean
declare function IsUnitInRange(whichUnit: unit?, otherUnit: unit?, distance: number): boolean
declare function IsUnitInRangeXY(whichUnit: unit?, x: number, y: number, distance: number): boolean
declare function IsUnitInRangeLoc(whichUnit: unit?, whichLocation: location?, distance: number): boolean
declare function IsUnitHidden(whichUnit: unit?): boolean
declare function IsUnitIllusion(whichUnit: unit?): boolean
declare function IsUnitInTransport(whichUnit: unit?, whichTransport: unit?): boolean
declare function IsUnitLoaded(whichUnit: unit?): boolean
declare function IsHeroUnitId(unitId: number): boolean
declare function IsUnitIdType(unitId: number, whichUnitType: unittype?): boolean
declare function UnitShareVision(whichUnit: unit?, whichPlayer: player?, share: boolean): ()
declare function UnitSuspendDecay(whichUnit: unit?, suspend: boolean): ()
declare function UnitAddType(whichUnit: unit?, whichUnitType: unittype?): boolean
declare function UnitRemoveType(whichUnit: unit?, whichUnitType: unittype?): boolean
declare function UnitAddAbility(whichUnit: unit?, abilityId: number): boolean
declare function UnitRemoveAbility(whichUnit: unit?, abilityId: number): boolean
declare function UnitMakeAbilityPermanent(whichUnit: unit?, permanent: boolean, abilityId: number): boolean
declare function UnitRemoveBuffs(whichUnit: unit?, removePositive: boolean, removeNegative: boolean): ()
declare function UnitRemoveBuffsEx(whichUnit: unit?, removePositive: boolean, removeNegative: boolean, magic: boolean, physical: boolean, timedLife: boolean, aura: boolean, autoDispel: boolean): ()
declare function UnitHasBuffsEx(whichUnit: unit?, removePositive: boolean, removeNegative: boolean, magic: boolean, physical: boolean, timedLife: boolean, aura: boolean, autoDispel: boolean): boolean
declare function UnitCountBuffsEx(whichUnit: unit?, removePositive: boolean, removeNegative: boolean, magic: boolean, physical: boolean, timedLife: boolean, aura: boolean, autoDispel: boolean): number
declare function UnitAddSleep(whichUnit: unit?, add: boolean): ()
declare function UnitCanSleep(whichUnit: unit?): boolean
declare function UnitAddSleepPerm(whichUnit: unit?, add: boolean): ()
declare function UnitCanSleepPerm(whichUnit: unit?): boolean
declare function UnitIsSleeping(whichUnit: unit?): boolean
declare function BlzUnitIsAlive(whichUnit: unit?): boolean
declare function UnitWakeUp(whichUnit: unit?): ()
declare function UnitApplyTimedLife(whichUnit: unit?, buffId: number, duration: number): ()
declare function UnitIgnoreAlarm(whichUnit: unit?, flag: boolean): boolean
declare function UnitIgnoreAlarmToggled(whichUnit: unit?): boolean
declare function UnitResetCooldown(whichUnit: unit?): ()
declare function UnitSetConstructionProgress(whichUnit: unit?, constructionPercentage: number): ()
declare function UnitSetUpgradeProgress(whichUnit: unit?, upgradePercentage: number): ()
declare function UnitPauseTimedLife(whichUnit: unit?, flag: boolean): ()
declare function UnitSetUsesAltIcon(whichUnit: unit?, flag: boolean): ()
declare function UnitDamagePoint(whichUnit: unit?, delay: number, radius: number, x: number, y: number, amount: number, attack: boolean, ranged: boolean, attackType: attacktype?, damageType: damagetype?, weaponType: weapontype?): boolean
declare function UnitDamageTarget(whichUnit: unit?, target: widget?, amount: number, attack: boolean, ranged: boolean, attackType: attacktype?, damageType: damagetype?, weaponType: weapontype?): boolean
declare function BlzUnitHeal(whichUnit: unit?, source: unit?, life: number, isItem: boolean, applyStatBonuses: boolean): number
declare function IssueImmediateOrder(whichUnit: unit?, order: string): boolean
declare function IssueImmediateOrderById(whichUnit: unit?, order: number): boolean
declare function IssuePointOrder(whichUnit: unit?, order: string, x: number, y: number): boolean
declare function IssuePointOrderLoc(whichUnit: unit?, order: string, whichLocation: location?): boolean
declare function IssuePointOrderById(whichUnit: unit?, order: number, x: number, y: number): boolean
declare function IssuePointOrderByIdLoc(whichUnit: unit?, order: number, whichLocation: location?): boolean
declare function IssueTargetOrder(whichUnit: unit?, order: string, targetWidget: widget?): boolean
declare function IssueTargetOrderById(whichUnit: unit?, order: number, targetWidget: widget?): boolean
declare function IssueInstantPointOrder(whichUnit: unit?, order: string, x: number, y: number, instantTargetWidget: widget?): boolean
declare function IssueInstantPointOrderById(whichUnit: unit?, order: number, x: number, y: number, instantTargetWidget: widget?): boolean
declare function IssueInstantTargetOrder(whichUnit: unit?, order: string, targetWidget: widget?, instantTargetWidget: widget?): boolean
declare function IssueInstantTargetOrderById(whichUnit: unit?, order: number, targetWidget: widget?, instantTargetWidget: widget?): boolean
declare function IssueBuildOrder(whichPeon: unit?, unitToBuild: string, x: number, y: number): boolean
declare function IssueBuildOrderById(whichPeon: unit?, unitId: number, x: number, y: number): boolean
declare function IssueNeutralImmediateOrder(forWhichPlayer: player?, neutralStructure: unit?, unitToBuild: string): boolean
declare function IssueNeutralImmediateOrderById(forWhichPlayer: player?, neutralStructure: unit?, unitId: number): boolean
declare function IssueNeutralPointOrder(forWhichPlayer: player?, neutralStructure: unit?, unitToBuild: string, x: number, y: number): boolean
declare function IssueNeutralPointOrderById(forWhichPlayer: player?, neutralStructure: unit?, unitId: number, x: number, y: number): boolean
declare function IssueNeutralTargetOrder(forWhichPlayer: player?, neutralStructure: unit?, unitToBuild: string, target: widget?): boolean
declare function IssueNeutralTargetOrderById(forWhichPlayer: player?, neutralStructure: unit?, unitId: number, target: widget?): boolean
declare function GetUnitCurrentOrder(whichUnit: unit?): number
declare function SetResourceAmount(whichUnit: unit?, amount: number): ()
declare function AddResourceAmount(whichUnit: unit?, amount: number): ()
declare function GetResourceAmount(whichUnit: unit?): number
declare function WaygateGetDestinationX(waygate: unit?): number
declare function WaygateGetDestinationY(waygate: unit?): number
declare function WaygateSetDestination(waygate: unit?, x: number, y: number): ()
declare function WaygateActivate(waygate: unit?, activate: boolean): ()
declare function WaygateIsActive(waygate: unit?): boolean
declare function AddItemToAllStock(itemId: number, currentStock: number, stockMax: number): ()
declare function AddItemToStock(whichUnit: unit?, itemId: number, currentStock: number, stockMax: number): ()
declare function AddUnitToAllStock(unitId: number, currentStock: number, stockMax: number): ()
declare function AddUnitToStock(whichUnit: unit?, unitId: number, currentStock: number, stockMax: number): ()
declare function RemoveItemFromAllStock(itemId: number): ()
declare function RemoveItemFromStock(whichUnit: unit?, itemId: number): ()
declare function RemoveUnitFromAllStock(unitId: number): ()
declare function RemoveUnitFromStock(whichUnit: unit?, unitId: number): ()
declare function SetAllItemTypeSlots(slots: number): ()
declare function SetAllUnitTypeSlots(slots: number): ()
declare function SetItemTypeSlots(whichUnit: unit?, slots: number): ()
declare function SetUnitTypeSlots(whichUnit: unit?, slots: number): ()
declare function GetUnitUserData(whichUnit: unit?): number
declare function SetUnitUserData(whichUnit: unit?, data: number): ()
declare function BlzResetUnitTalents(whichUnit: unit?): ()
declare function Player(number: number): player
declare function GetLocalPlayer(): player
declare function IsPlayerAlly(whichPlayer: player?, otherPlayer: player?): boolean
declare function IsPlayerEnemy(whichPlayer: player?, otherPlayer: player?): boolean
declare function IsPlayerInForce(whichPlayer: player?, whichForce: force?): boolean
declare function IsPlayerObserver(whichPlayer: player?): boolean
declare function IsVisibleToPlayer(x: number, y: number, whichPlayer: player?): boolean
declare function IsLocationVisibleToPlayer(whichLocation: location?, whichPlayer: player?): boolean
declare function IsFoggedToPlayer(x: number, y: number, whichPlayer: player?): boolean
declare function IsLocationFoggedToPlayer(whichLocation: location?, whichPlayer: player?): boolean
declare function IsMaskedToPlayer(x: number, y: number, whichPlayer: player?): boolean
declare function IsLocationMaskedToPlayer(whichLocation: location?, whichPlayer: player?): boolean
declare function GetPlayerRace(whichPlayer: player?): race
declare function GetPlayerId(whichPlayer: player?): number
declare function GetPlayerUnitCount(whichPlayer: player?, includeIncomplete: boolean): number
declare function GetPlayerTypedUnitCount(whichPlayer: player?, unitName: string, includeIncomplete: boolean, includeUpgrades: boolean): number
declare function GetPlayerStructureCount(whichPlayer: player?, includeIncomplete: boolean): number
declare function GetPlayerState(whichPlayer: player?, whichPlayerState: playerstate?): number
declare function GetPlayerScore(whichPlayer: player?, whichPlayerScore: playerscore?): number
declare function GetPlayerAlliance(sourcePlayer: player?, otherPlayer: player?, whichAllianceSetting: alliancetype?): boolean
declare function GetPlayerHandicap(whichPlayer: player?): number
declare function GetPlayerHandicapXP(whichPlayer: player?): number
declare function GetPlayerHandicapReviveTime(whichPlayer: player?): number
declare function GetPlayerHandicapDamage(whichPlayer: player?): number
declare function SetPlayerHandicap(whichPlayer: player?, handicap: number): ()
declare function SetPlayerHandicapXP(whichPlayer: player?, handicap: number): ()
declare function SetPlayerHandicapReviveTime(whichPlayer: player?, handicap: number): ()
declare function SetPlayerHandicapDamage(whichPlayer: player?, handicap: number): ()
declare function SetPlayerTechMaxAllowed(whichPlayer: player?, techid: number, maximum: number): ()
declare function GetPlayerTechMaxAllowed(whichPlayer: player?, techid: number): number
declare function AddPlayerTechResearched(whichPlayer: player?, techid: number, levels: number): ()
declare function SetPlayerTechResearched(whichPlayer: player?, techid: number, setToLevel: number): ()
declare function GetPlayerTechResearched(whichPlayer: player?, techid: number, specificonly: boolean): boolean
declare function GetPlayerTechCount(whichPlayer: player?, techid: number, specificonly: boolean): number
declare function SetPlayerUnitsOwner(whichPlayer: player?, newOwner: number): ()
declare function CripplePlayer(whichPlayer: player?, toWhichPlayers: force?, flag: boolean): ()
declare function SetPlayerAbilityAvailable(whichPlayer: player?, abilid: number, avail: boolean): ()
declare function SetPlayerState(whichPlayer: player?, whichPlayerState: playerstate?, value: number): ()
declare function RemovePlayer(whichPlayer: player?, gameResult: playergameresult?): ()
declare function CachePlayerHeroData(whichPlayer: player?): ()
declare function SetFogStateRect(forWhichPlayer: player?, whichState: fogstate?, where: rect?, useSharedVision: boolean): ()
declare function SetFogStateRadius(forWhichPlayer: player?, whichState: fogstate?, centerx: number, centerY: number, radius: number, useSharedVision: boolean): ()
declare function SetFogStateRadiusLoc(forWhichPlayer: player?, whichState: fogstate?, center: location?, radius: number, useSharedVision: boolean): ()
declare function FogMaskEnable(enable: boolean): ()
declare function IsFogMaskEnabled(): boolean
declare function FogEnable(enable: boolean): ()
declare function IsFogEnabled(): boolean
declare function CreateFogModifierRect(forWhichPlayer: player?, whichState: fogstate?, where: rect?, useSharedVision: boolean, afterUnits: boolean): fogmodifier
declare function CreateFogModifierRadius(forWhichPlayer: player?, whichState: fogstate?, centerx: number, centerY: number, radius: number, useSharedVision: boolean, afterUnits: boolean): fogmodifier
declare function CreateFogModifierRadiusLoc(forWhichPlayer: player?, whichState: fogstate?, center: location?, radius: number, useSharedVision: boolean, afterUnits: boolean): fogmodifier
declare function DestroyFogModifier(whichFogModifier: fogmodifier?): ()
declare function FogModifierStart(whichFogModifier: fogmodifier?): ()
declare function FogModifierStop(whichFogModifier: fogmodifier?): ()
declare function VersionGet(): version
declare function VersionCompatible(whichVersion: version?): boolean
declare function VersionSupported(whichVersion: version?): boolean
declare function EndGame(doScoreScreen: boolean): ()
declare function ChangeLevel(newLevel: string, doScoreScreen: boolean): ()
declare function RestartGame(doScoreScreen: boolean): ()
declare function ReloadGame(): ()
declare function SetCampaignMenuRace(r: race?): ()
declare function SetCampaignMenuRaceEx(campaignIndex: number): ()
declare function ForceCampaignSelectScreen(): ()
declare function LoadGame(saveFileName: string, doScoreScreen: boolean): ()
declare function SaveGame(saveFileName: string): ()
declare function RenameSaveDirectory(sourceDirName: string, destDirName: string): boolean
declare function RemoveSaveDirectory(sourceDirName: string): boolean
declare function CopySaveGame(sourceSaveName: string, destSaveName: string): boolean
declare function SaveGameExists(saveName: string): boolean
declare function SetMaxCheckpointSaves(maxCheckpointSaves: number): ()
declare function SaveGameCheckpoint(saveFileName: string, showWindow: boolean): ()
declare function SyncSelections(): ()
declare function SetFloatGameState(whichFloatGameState: fgamestate?, value: number): ()
declare function GetFloatGameState(whichFloatGameState: fgamestate?): number
declare function SetIntegerGameState(whichIntegerGameState: igamestate?, value: number): ()
declare function GetIntegerGameState(whichIntegerGameState: igamestate?): number
declare function SetTutorialCleared(cleared: boolean): ()
declare function SetMissionAvailable(campaignNumber: number, missionNumber: number, available: boolean): ()
declare function SetCampaignAvailable(campaignNumber: number, available: boolean): ()
declare function SetOpCinematicAvailable(campaignNumber: number, available: boolean): ()
declare function SetEdCinematicAvailable(campaignNumber: number, available: boolean): ()
declare function GetDefaultDifficulty(): gamedifficulty
declare function SetDefaultDifficulty(g: gamedifficulty?): ()
declare function SetCustomCampaignButtonVisible(whichButton: number, visible: boolean): ()
declare function GetCustomCampaignButtonVisible(whichButton: number): boolean
declare function DoNotSaveReplay(): ()
declare function DialogCreate(): dialog
declare function DialogDestroy(whichDialog: dialog?): ()
declare function DialogClear(whichDialog: dialog?): ()
declare function DialogSetMessage(whichDialog: dialog?, messageText: string): ()
declare function DialogAddButton(whichDialog: dialog?, buttonText: string, hotkey: number): button
declare function DialogAddQuitButton(whichDialog: dialog?, doScoreScreen: boolean, buttonText: string, hotkey: number): button
declare function DialogDisplay(whichPlayer: player?, whichDialog: dialog?, flag: boolean): ()
declare function ReloadGameCachesFromDisk(): boolean
declare function InitGameCache(campaignFile: string): gamecache
declare function SaveGameCache(whichCache: gamecache?): boolean
declare function StoreInteger(cache: gamecache?, missionKey: string, key: string, value: number): ()
declare function StoreReal(cache: gamecache?, missionKey: string, key: string, value: number): ()
declare function StoreBoolean(cache: gamecache?, missionKey: string, key: string, value: boolean): ()
declare function StoreUnit(cache: gamecache?, missionKey: string, key: string, whichUnit: unit?): boolean
declare function StoreString(cache: gamecache?, missionKey: string, key: string, value: string): boolean
declare function SyncStoredInteger(cache: gamecache?, missionKey: string, key: string): ()
declare function SyncStoredReal(cache: gamecache?, missionKey: string, key: string): ()
declare function SyncStoredBoolean(cache: gamecache?, missionKey: string, key: string): ()
declare function SyncStoredUnit(cache: gamecache?, missionKey: string, key: string): ()
declare function SyncStoredString(cache: gamecache?, missionKey: string, key: string): ()
declare function HaveStoredInteger(cache: gamecache?, missionKey: string, key: string): boolean
declare function HaveStoredReal(cache: gamecache?, missionKey: string, key: string): boolean
declare function HaveStoredBoolean(cache: gamecache?, missionKey: string, key: string): boolean
declare function HaveStoredUnit(cache: gamecache?, missionKey: string, key: string): boolean
declare function HaveStoredString(cache: gamecache?, missionKey: string, key: string): boolean
declare function FlushGameCache(cache: gamecache?): ()
declare function FlushStoredMission(cache: gamecache?, missionKey: string): ()
declare function FlushStoredInteger(cache: gamecache?, missionKey: string, key: string): ()
declare function FlushStoredReal(cache: gamecache?, missionKey: string, key: string): ()
declare function FlushStoredBoolean(cache: gamecache?, missionKey: string, key: string): ()
declare function FlushStoredUnit(cache: gamecache?, missionKey: string, key: string): ()
declare function FlushStoredString(cache: gamecache?, missionKey: string, key: string): ()
declare function GetStoredInteger(cache: gamecache?, missionKey: string, key: string): number
declare function GetStoredReal(cache: gamecache?, missionKey: string, key: string): number
declare function GetStoredBoolean(cache: gamecache?, missionKey: string, key: string): boolean
declare function GetStoredString(cache: gamecache?, missionKey: string, key: string): string
declare function RestoreUnit(cache: gamecache?, missionKey: string, key: string, forWhichPlayer: player?, x: number, y: number, facing: number): unit
declare function InitHashtable(): hashtable
declare function SaveInteger(table: hashtable?, parentKey: number, childKey: number, value: number): ()
declare function SaveReal(table: hashtable?, parentKey: number, childKey: number, value: number): ()
declare function SaveBoolean(table: hashtable?, parentKey: number, childKey: number, value: boolean): ()
declare function SaveStr(table: hashtable?, parentKey: number, childKey: number, value: string): boolean
declare function SavePlayerHandle(table: hashtable?, parentKey: number, childKey: number, whichPlayer: player?): boolean
declare function SaveWidgetHandle(table: hashtable?, parentKey: number, childKey: number, whichWidget: widget?): boolean
declare function SaveDestructableHandle(table: hashtable?, parentKey: number, childKey: number, whichDestructable: destructable?): boolean
declare function SaveItemHandle(table: hashtable?, parentKey: number, childKey: number, whichItem: item?): boolean
declare function SaveUnitHandle(table: hashtable?, parentKey: number, childKey: number, whichUnit: unit?): boolean
declare function SaveAbilityHandle(table: hashtable?, parentKey: number, childKey: number, whichAbility: ability?): boolean
declare function SaveTimerHandle(table: hashtable?, parentKey: number, childKey: number, whichTimer: timer?): boolean
declare function SaveTriggerHandle(table: hashtable?, parentKey: number, childKey: number, whichTrigger: trigger?): boolean
declare function SaveTriggerConditionHandle(table: hashtable?, parentKey: number, childKey: number, whichTriggercondition: triggercondition?): boolean
declare function SaveTriggerActionHandle(table: hashtable?, parentKey: number, childKey: number, whichTriggeraction: triggeraction?): boolean
declare function SaveTriggerEventHandle(table: hashtable?, parentKey: number, childKey: number, whichEvent: event?): boolean
declare function SaveForceHandle(table: hashtable?, parentKey: number, childKey: number, whichForce: force?): boolean
declare function SaveGroupHandle(table: hashtable?, parentKey: number, childKey: number, whichGroup: group?): boolean
declare function SaveLocationHandle(table: hashtable?, parentKey: number, childKey: number, whichLocation: location?): boolean
declare function SaveRectHandle(table: hashtable?, parentKey: number, childKey: number, whichRect: rect?): boolean
declare function SaveBooleanExprHandle(table: hashtable?, parentKey: number, childKey: number, whichBoolexpr: boolexpr?): boolean
declare function SaveSoundHandle(table: hashtable?, parentKey: number, childKey: number, whichSound: sound?): boolean
declare function SaveEffectHandle(table: hashtable?, parentKey: number, childKey: number, whichEffect: effect?): boolean
declare function SaveUnitPoolHandle(table: hashtable?, parentKey: number, childKey: number, whichUnitpool: unitpool?): boolean
declare function SaveItemPoolHandle(table: hashtable?, parentKey: number, childKey: number, whichItempool: itempool?): boolean
declare function SaveQuestHandle(table: hashtable?, parentKey: number, childKey: number, whichQuest: quest?): boolean
declare function SaveQuestItemHandle(table: hashtable?, parentKey: number, childKey: number, whichQuestitem: questitem?): boolean
declare function SaveDefeatConditionHandle(table: hashtable?, parentKey: number, childKey: number, whichDefeatcondition: defeatcondition?): boolean
declare function SaveTimerDialogHandle(table: hashtable?, parentKey: number, childKey: number, whichTimerdialog: timerdialog?): boolean
declare function SaveLeaderboardHandle(table: hashtable?, parentKey: number, childKey: number, whichLeaderboard: leaderboard?): boolean
declare function SaveMultiboardHandle(table: hashtable?, parentKey: number, childKey: number, whichMultiboard: multiboard?): boolean
declare function SaveMultiboardItemHandle(table: hashtable?, parentKey: number, childKey: number, whichMultiboarditem: multiboarditem?): boolean
declare function SaveTrackableHandle(table: hashtable?, parentKey: number, childKey: number, whichTrackable: trackable?): boolean
declare function SaveDialogHandle(table: hashtable?, parentKey: number, childKey: number, whichDialog: dialog?): boolean
declare function SaveButtonHandle(table: hashtable?, parentKey: number, childKey: number, whichButton: button?): boolean
declare function SaveTextTagHandle(table: hashtable?, parentKey: number, childKey: number, whichTexttag: texttag?): boolean
declare function SaveLightningHandle(table: hashtable?, parentKey: number, childKey: number, whichLightning: lightning?): boolean
declare function SaveImageHandle(table: hashtable?, parentKey: number, childKey: number, whichImage: image?): boolean
declare function SaveUbersplatHandle(table: hashtable?, parentKey: number, childKey: number, whichUbersplat: ubersplat?): boolean
declare function SaveRegionHandle(table: hashtable?, parentKey: number, childKey: number, whichRegion: region?): boolean
declare function SaveFogStateHandle(table: hashtable?, parentKey: number, childKey: number, whichFogState: fogstate?): boolean
declare function SaveFogModifierHandle(table: hashtable?, parentKey: number, childKey: number, whichFogModifier: fogmodifier?): boolean
declare function SaveAgentHandle(table: hashtable?, parentKey: number, childKey: number, whichAgent: agent?): boolean
declare function SaveHashtableHandle(table: hashtable?, parentKey: number, childKey: number, whichHashtable: hashtable?): boolean
declare function SaveFrameHandle(table: hashtable?, parentKey: number, childKey: number, whichFrameHandle: framehandle?): boolean
declare function LoadInteger(table: hashtable?, parentKey: number, childKey: number): number
declare function LoadReal(table: hashtable?, parentKey: number, childKey: number): number
declare function LoadBoolean(table: hashtable?, parentKey: number, childKey: number): boolean
declare function LoadStr(table: hashtable?, parentKey: number, childKey: number): string
declare function LoadPlayerHandle(table: hashtable?, parentKey: number, childKey: number): player
declare function LoadWidgetHandle(table: hashtable?, parentKey: number, childKey: number): widget
declare function LoadDestructableHandle(table: hashtable?, parentKey: number, childKey: number): destructable
declare function LoadItemHandle(table: hashtable?, parentKey: number, childKey: number): item
declare function LoadUnitHandle(table: hashtable?, parentKey: number, childKey: number): unit
declare function LoadAbilityHandle(table: hashtable?, parentKey: number, childKey: number): ability
declare function LoadTimerHandle(table: hashtable?, parentKey: number, childKey: number): timer
declare function LoadTriggerHandle(table: hashtable?, parentKey: number, childKey: number): trigger
declare function LoadTriggerConditionHandle(table: hashtable?, parentKey: number, childKey: number): triggercondition
declare function LoadTriggerActionHandle(table: hashtable?, parentKey: number, childKey: number): triggeraction
declare function LoadTriggerEventHandle(table: hashtable?, parentKey: number, childKey: number): event
declare function LoadForceHandle(table: hashtable?, parentKey: number, childKey: number): force
declare function LoadGroupHandle(table: hashtable?, parentKey: number, childKey: number): group
declare function LoadLocationHandle(table: hashtable?, parentKey: number, childKey: number): location
declare function LoadRectHandle(table: hashtable?, parentKey: number, childKey: number): rect
declare function LoadBooleanExprHandle(table: hashtable?, parentKey: number, childKey: number): boolexpr
declare function LoadSoundHandle(table: hashtable?, parentKey: number, childKey: number): sound
declare function LoadEffectHandle(table: hashtable?, parentKey: number, childKey: number): effect
declare function LoadUnitPoolHandle(table: hashtable?, parentKey: number, childKey: number): unitpool
declare function LoadItemPoolHandle(table: hashtable?, parentKey: number, childKey: number): itempool
declare function LoadQuestHandle(table: hashtable?, parentKey: number, childKey: number): quest
declare function LoadQuestItemHandle(table: hashtable?, parentKey: number, childKey: number): questitem
declare function LoadDefeatConditionHandle(table: hashtable?, parentKey: number, childKey: number): defeatcondition
declare function LoadTimerDialogHandle(table: hashtable?, parentKey: number, childKey: number): timerdialog
declare function LoadLeaderboardHandle(table: hashtable?, parentKey: number, childKey: number): leaderboard
declare function LoadMultiboardHandle(table: hashtable?, parentKey: number, childKey: number): multiboard
declare function LoadMultiboardItemHandle(table: hashtable?, parentKey: number, childKey: number): multiboarditem
declare function LoadTrackableHandle(table: hashtable?, parentKey: number, childKey: number): trackable
declare function LoadDialogHandle(table: hashtable?, parentKey: number, childKey: number): dialog
declare function LoadButtonHandle(table: hashtable?, parentKey: number, childKey: number): button
declare function LoadTextTagHandle(table: hashtable?, parentKey: number, childKey: number): texttag
declare function LoadLightningHandle(table: hashtable?, parentKey: number, childKey: number): lightning
declare function LoadImageHandle(table: hashtable?, parentKey: number, childKey: number): image
declare function LoadUbersplatHandle(table: hashtable?, parentKey: number, childKey: number): ubersplat
declare function LoadRegionHandle(table: hashtable?, parentKey: number, childKey: number): region
declare function LoadFogStateHandle(table: hashtable?, parentKey: number, childKey: number): fogstate
declare function LoadFogModifierHandle(table: hashtable?, parentKey: number, childKey: number): fogmodifier
declare function LoadHashtableHandle(table: hashtable?, parentKey: number, childKey: number): hashtable
declare function LoadFrameHandle(table: hashtable?, parentKey: number, childKey: number): framehandle
declare function HaveSavedInteger(table: hashtable?, parentKey: number, childKey: number): boolean
declare function HaveSavedReal(table: hashtable?, parentKey: number, childKey: number): boolean
declare function HaveSavedBoolean(table: hashtable?, parentKey: number, childKey: number): boolean
declare function HaveSavedString(table: hashtable?, parentKey: number, childKey: number): boolean
declare function HaveSavedHandle(table: hashtable?, parentKey: number, childKey: number): boolean
declare function RemoveSavedInteger(table: hashtable?, parentKey: number, childKey: number): ()
declare function RemoveSavedReal(table: hashtable?, parentKey: number, childKey: number): ()
declare function RemoveSavedBoolean(table: hashtable?, parentKey: number, childKey: number): ()
declare function RemoveSavedString(table: hashtable?, parentKey: number, childKey: number): ()
declare function RemoveSavedHandle(table: hashtable?, parentKey: number, childKey: number): ()
declare function FlushParentHashtable(table: hashtable?): ()
declare function FlushChildHashtable(table: hashtable?, parentKey: number): ()
declare function GetRandomInt(lowBound: number, highBound: number): number
declare function GetRandomReal(lowBound: number, highBound: number): number
declare function CreateUnitPool(): unitpool
declare function DestroyUnitPool(whichPool: unitpool?): ()
declare function UnitPoolAddUnitType(whichPool: unitpool?, unitId: number, weight: number): ()
declare function UnitPoolRemoveUnitType(whichPool: unitpool?, unitId: number): ()
declare function PlaceRandomUnit(whichPool: unitpool?, forWhichPlayer: player?, x: number, y: number, facing: number): unit
declare function CreateItemPool(): itempool
declare function DestroyItemPool(whichItemPool: itempool?): ()
declare function ItemPoolAddItemType(whichItemPool: itempool?, itemId: number, weight: number): ()
declare function ItemPoolRemoveItemType(whichItemPool: itempool?, itemId: number): ()
declare function PlaceRandomItem(whichItemPool: itempool?, x: number, y: number): item
declare function ChooseRandomCreep(level: number): number
declare function ChooseRandomNPBuilding(): number
declare function ChooseRandomItem(level: number): number
declare function ChooseRandomItemEx(whichType: itemtype?, level: number): number
declare function ChooseRandomItemExWithFilter(whichType: itemtype?, level: number, whichEquipmentType: equipmentType?, whichTag: itemTag?): number
declare function ChooseRandomItemExWithFilterAndIncludes(whichType: itemtype?, level: number, whichEquipmentType: equipmentType?, whichTag: itemTag?, includeInvalidMorphs: boolean, includeNonPickRandom: boolean): number
declare function SetRandomSeed(seed: number): ()
declare function SetTerrainFog(a: number, b: number, c: number, d: number, e: number): ()
declare function ResetTerrainFog(): ()
declare function SetUnitFog(a: number, b: number, c: number, d: number, e: number): ()
declare function SetTerrainFogEx(style: number, zstart: number, zend: number, density: number, red: number, green: number, blue: number): ()
declare function SetTerrainFogExV(style: number, zstart: number, zend: number, density: number, heightStart: number, heightEnd: number, linearStart: number, linearEnd: number, red: number, green: number, blue: number): ()
declare function BlzSetTerrainFogStyle(style: fogstyle?): ()
declare function BlzSetTerrainFogZStart(zStart: number): ()
declare function BlzSetTerrainFogZEnd(ZEnd: number): ()
declare function BlzSetTerrainFogDensity(density: number): ()
declare function BlzSetTerrainFogHeightStart(heightStart: number): ()
declare function BlzSetTerrainFogHeightEnd(heightEnd: number): ()
declare function BlzSetTerrainFogLinearStart(linearStart: number): ()
declare function BlzSetTerrainFogLinearEnd(linearEnd: number): ()
declare function BlzSetTerrainFogMaxLinearDensity(maxLinearDensity: number): ()
declare function BlzSetTerrainFogDrawOverSky(drawOverSky: boolean): ()
declare function BlzSetTerrainFogColor(red: number, green: number, blue: number): ()
declare function DisplayTextToPlayer(toPlayer: player?, x: number, y: number, message: string): ()
declare function DisplayTimedTextToPlayer(toPlayer: player?, x: number, y: number, duration: number, message: string): ()
declare function DisplayTimedTextFromPlayer(toPlayer: player?, x: number, y: number, duration: number, message: string): ()
declare function ClearTextMessages(): ()
declare function SetDayNightModels(terrainDNCFile: string, unitDNCFile: string): ()
declare function SetPortraitLight(portraitDNCFile: string): ()
declare function SetSkyModel(skyModelFile: string): ()
declare function EnableUserControl(b: boolean): ()
declare function EnableUserUI(b: boolean): ()
declare function SuspendTimeOfDay(b: boolean): ()
declare function SetTimeOfDayScale(r: number): ()
declare function GetTimeOfDayScale(): number
declare function ShowInterface(flag: boolean, fadeDuration: number): ()
declare function PauseGame(flag: boolean): ()
declare function UnitAddIndicator(whichUnit: unit?, red: number, green: number, blue: number, alpha: number): ()
declare function AddIndicator(whichWidget: widget?, red: number, green: number, blue: number, alpha: number): ()
declare function PingMinimap(x: number, y: number, duration: number): ()
declare function PingMinimapEx(x: number, y: number, duration: number, red: number, green: number, blue: number, extraEffects: boolean): ()
declare function CreateMinimapIconOnUnit(whichUnit: unit?, red: number, green: number, blue: number, pingPath: string, fogVisibility: fogstate?): minimapicon
declare function CreateMinimapIconAtLoc(where: location?, red: number, green: number, blue: number, pingPath: string, fogVisibility: fogstate?): minimapicon
declare function CreateMinimapIcon(x: number, y: number, red: number, green: number, blue: number, pingPath: string, fogVisibility: fogstate?): minimapicon
declare function SkinManagerGetLocalPath(key: string): string
declare function DestroyMinimapIcon(pingId: minimapicon?): ()
declare function SetMinimapIconVisible(whichMinimapIcon: minimapicon?, visible: boolean): ()
declare function SetMinimapIconOrphanDestroy(whichMinimapIcon: minimapicon?, doDestroy: boolean): ()
declare function EnableOcclusion(flag: boolean): ()
declare function SetIntroShotText(introText: string): ()
declare function SetIntroShotModel(introModelPath: string): ()
declare function EnableWorldFogBoundary(b: boolean): ()
declare function PlayModelCinematic(modelName: string): ()
declare function BlzPreloadModelCinematicGame(modelName: string): boolean
declare function BlzGetModelCinematicGameShotCount(): number
declare function BlzGetModelCinematicGameCurrentShot(): number
declare function BlzGetModelCinematicGameRemainingTime(): number
declare function BlzPlayModelCinematicGameAtPosition(modelName: string, posX: number, posY: number, posZ: number, RotZ: number): ()
declare function BlzSetCinematicEnabledDE(enable: boolean): ()
declare function BlzSetMinShadowCastingPointLightCount(count: number): ()
declare function BlzGetMinShadowCastingPointLightCount(): number
declare function PlayCinematic(movieName: string): ()
declare function ForceUIKey(key: string): ()
declare function ForceUICancel(): ()
declare function DisplayLoadDialog(): ()
declare function SetAltMinimapIcon(iconPath: string): ()
declare function DisableRestartMission(flag: boolean): ()
declare function CreateTextTag(): texttag
declare function DestroyTextTag(t: texttag?): ()
declare function SetTextTagText(t: texttag?, s: string, height: number): ()
declare function SetTextTagPos(t: texttag?, x: number, y: number, heightOffset: number): ()
declare function SetTextTagPosUnit(t: texttag?, whichUnit: unit?, heightOffset: number): ()
declare function SetTextTagColor(t: texttag?, red: number, green: number, blue: number, alpha: number): ()
declare function SetTextTagVelocity(t: texttag?, xvel: number, yvel: number): ()
declare function SetTextTagVisibility(t: texttag?, flag: boolean): ()
declare function SetTextTagSuspended(t: texttag?, flag: boolean): ()
declare function SetTextTagPermanent(t: texttag?, flag: boolean): ()
declare function SetTextTagAge(t: texttag?, age: number): ()
declare function SetTextTagLifespan(t: texttag?, lifespan: number): ()
declare function SetTextTagFadepoint(t: texttag?, fadepoint: number): ()
declare function SetReservedLocalHeroButtons(reserved: number): ()
declare function GetAllyColorFilterState(): number
declare function SetAllyColorFilterState(state: number): ()
declare function GetCreepCampFilterState(): boolean
declare function SetCreepCampFilterState(state: boolean): ()
declare function EnableMinimapFilterButtons(enableAlly: boolean, enableCreep: boolean): ()
declare function EnableDragSelect(state: boolean, ui: boolean): ()
declare function EnablePreSelect(state: boolean, ui: boolean): ()
declare function EnableSelect(state: boolean, ui: boolean): ()
declare function BlzGetHUDScale(): number
declare function BlzSetHUDScale(percentage: number): ()
declare function BlzLockHUDScale(): ()
declare function BlzUnlockHUDScale(): ()
declare function CreateTrackable(trackableModelPath: string, x: number, y: number, facing: number): trackable
declare function CreateQuest(): quest
declare function DestroyQuest(whichQuest: quest?): ()
declare function QuestSetTitle(whichQuest: quest?, title: string): ()
declare function QuestSetDescription(whichQuest: quest?, description: string): ()
declare function QuestSetIconPath(whichQuest: quest?, iconPath: string): ()
declare function QuestSetRequired(whichQuest: quest?, required: boolean): ()
declare function QuestSetCompleted(whichQuest: quest?, completed: boolean): ()
declare function QuestSetDiscovered(whichQuest: quest?, discovered: boolean): ()
declare function QuestSetFailed(whichQuest: quest?, failed: boolean): ()
declare function QuestSetEnabled(whichQuest: quest?, enabled: boolean): ()
declare function IsQuestRequired(whichQuest: quest?): boolean
declare function IsQuestCompleted(whichQuest: quest?): boolean
declare function IsQuestDiscovered(whichQuest: quest?): boolean
declare function IsQuestFailed(whichQuest: quest?): boolean
declare function IsQuestEnabled(whichQuest: quest?): boolean
declare function QuestCreateItem(whichQuest: quest?): questitem
declare function QuestItemSetDescription(whichQuestItem: questitem?, description: string): ()
declare function QuestItemSetCompleted(whichQuestItem: questitem?, completed: boolean): ()
declare function IsQuestItemCompleted(whichQuestItem: questitem?): boolean
declare function CreateDefeatCondition(): defeatcondition
declare function DestroyDefeatCondition(whichCondition: defeatcondition?): ()
declare function DefeatConditionSetDescription(whichCondition: defeatcondition?, description: string): ()
declare function FlashQuestDialogButton(): ()
declare function ForceQuestDialogUpdate(): ()
declare function CreateTimerDialog(t: timer?): timerdialog
declare function DestroyTimerDialog(whichDialog: timerdialog?): ()
declare function TimerDialogSetTitle(whichDialog: timerdialog?, title: string): ()
declare function TimerDialogSetTitleColor(whichDialog: timerdialog?, red: number, green: number, blue: number, alpha: number): ()
declare function TimerDialogSetTimeColor(whichDialog: timerdialog?, red: number, green: number, blue: number, alpha: number): ()
declare function TimerDialogSetSpeed(whichDialog: timerdialog?, speedMultFactor: number): ()
declare function TimerDialogDisplay(whichDialog: timerdialog?, display: boolean): ()
declare function IsTimerDialogDisplayed(whichDialog: timerdialog?): boolean
declare function TimerDialogSetRealTimeRemaining(whichDialog: timerdialog?, timeRemaining: number): ()
declare function CreateLeaderboard(): leaderboard
declare function DestroyLeaderboard(lb: leaderboard?): ()
declare function LeaderboardDisplay(lb: leaderboard?, show: boolean): ()
declare function IsLeaderboardDisplayed(lb: leaderboard?): boolean
declare function LeaderboardGetItemCount(lb: leaderboard?): number
declare function LeaderboardSetSizeByItemCount(lb: leaderboard?, count: number): ()
declare function LeaderboardAddItem(lb: leaderboard?, label: string, value: number, p: player?): ()
declare function LeaderboardRemoveItem(lb: leaderboard?, index: number): ()
declare function LeaderboardRemovePlayerItem(lb: leaderboard?, p: player?): ()
declare function LeaderboardClear(lb: leaderboard?): ()
declare function LeaderboardSortItemsByValue(lb: leaderboard?, ascending: boolean): ()
declare function LeaderboardSortItemsByPlayer(lb: leaderboard?, ascending: boolean): ()
declare function LeaderboardSortItemsByLabel(lb: leaderboard?, ascending: boolean): ()
declare function LeaderboardHasPlayerItem(lb: leaderboard?, p: player?): boolean
declare function LeaderboardGetPlayerIndex(lb: leaderboard?, p: player?): number
declare function LeaderboardSetLabel(lb: leaderboard?, label: string): ()
declare function LeaderboardGetLabelText(lb: leaderboard?): string
declare function PlayerSetLeaderboard(toPlayer: player?, lb: leaderboard?): ()
declare function PlayerGetLeaderboard(toPlayer: player?): leaderboard
declare function LeaderboardSetLabelColor(lb: leaderboard?, red: number, green: number, blue: number, alpha: number): ()
declare function LeaderboardSetValueColor(lb: leaderboard?, red: number, green: number, blue: number, alpha: number): ()
declare function LeaderboardSetStyle(lb: leaderboard?, showLabel: boolean, showNames: boolean, showValues: boolean, showIcons: boolean): ()
declare function LeaderboardSetItemValue(lb: leaderboard?, whichItem: number, val: number): ()
declare function LeaderboardSetItemLabel(lb: leaderboard?, whichItem: number, val: string): ()
declare function LeaderboardSetItemStyle(lb: leaderboard?, whichItem: number, showLabel: boolean, showValue: boolean, showIcon: boolean): ()
declare function LeaderboardSetItemLabelColor(lb: leaderboard?, whichItem: number, red: number, green: number, blue: number, alpha: number): ()
declare function LeaderboardSetItemValueColor(lb: leaderboard?, whichItem: number, red: number, green: number, blue: number, alpha: number): ()
declare function CreateMultiboard(): multiboard
declare function DestroyMultiboard(lb: multiboard?): ()
declare function MultiboardDisplay(lb: multiboard?, show: boolean): ()
declare function IsMultiboardDisplayed(lb: multiboard?): boolean
declare function MultiboardMinimize(lb: multiboard?, minimize: boolean): ()
declare function IsMultiboardMinimized(lb: multiboard?): boolean
declare function MultiboardClear(lb: multiboard?): ()
declare function MultiboardSetTitleText(lb: multiboard?, label: string): ()
declare function MultiboardGetTitleText(lb: multiboard?): string
declare function MultiboardSetTitleTextColor(lb: multiboard?, red: number, green: number, blue: number, alpha: number): ()
declare function MultiboardGetRowCount(lb: multiboard?): number
declare function MultiboardGetColumnCount(lb: multiboard?): number
declare function MultiboardSetColumnCount(lb: multiboard?, count: number): ()
declare function MultiboardSetRowCount(lb: multiboard?, count: number): ()
declare function MultiboardSetItemsStyle(lb: multiboard?, showValues: boolean, showIcons: boolean): ()
declare function MultiboardSetItemsValue(lb: multiboard?, value: string): ()
declare function MultiboardSetItemsValueColor(lb: multiboard?, red: number, green: number, blue: number, alpha: number): ()
declare function MultiboardSetItemsWidth(lb: multiboard?, width: number): ()
declare function MultiboardSetItemsIcon(lb: multiboard?, iconPath: string): ()
declare function MultiboardGetItem(lb: multiboard?, row: number, column: number): multiboarditem
declare function MultiboardReleaseItem(mbi: multiboarditem?): ()
declare function MultiboardSetItemStyle(mbi: multiboarditem?, showValue: boolean, showIcon: boolean): ()
declare function MultiboardSetItemValue(mbi: multiboarditem?, val: string): ()
declare function MultiboardSetItemValueColor(mbi: multiboarditem?, red: number, green: number, blue: number, alpha: number): ()
declare function MultiboardSetItemWidth(mbi: multiboarditem?, width: number): ()
declare function MultiboardSetItemIcon(mbi: multiboarditem?, iconFileName: string): ()
declare function MultiboardSuppressDisplay(flag: boolean): ()
declare function SetCameraPosition(x: number, y: number): ()
declare function SetCameraQuickPosition(x: number, y: number): ()
declare function SetCameraBounds(x1: number, y1: number, x2: number, y2: number, x3: number, y3: number, x4: number, y4: number): ()
declare function StopCamera(): ()
declare function ResetToGameCamera(duration: number): ()
declare function PanCameraTo(x: number, y: number): ()
declare function PanCameraToTimed(x: number, y: number, duration: number): ()
declare function PanCameraToWithZ(x: number, y: number, zOffsetDest: number): ()
declare function PanCameraToTimedWithZ(x: number, y: number, zOffsetDest: number, duration: number): ()
declare function SetCinematicCamera(cameraModelFile: string): ()
declare function SetCameraRotateMode(x: number, y: number, radiansToSweep: number, duration: number): ()
declare function SetCameraField(whichField: camerafield?, value: number, duration: number): ()
declare function AdjustCameraField(whichField: camerafield?, offset: number, duration: number): ()
declare function SetCameraFieldControlledByInput(whichField: camerafield?, controlled: boolean): ()
declare function GetCameraFieldControlledByInput(whichField: camerafield?): boolean
declare function SetCameraTargetController(whichUnit: unit?, xoffset: number, yoffset: number, inheritOrientation: boolean): ()
declare function SetCameraOrientController(whichUnit: unit?, xoffset: number, yoffset: number): ()
declare function BlzGetCameraAllowsHotkeyTargetLock(): boolean
declare function BlzSetCameraAllowsHotkeyTargetLock(allows: boolean): ()
declare function BlzCameraSetCameraType(cameraType: number): ()
declare function BlzCameraGetCameraType(): number
declare function CreateCameraSetup(): camerasetup
declare function CameraSetupSetField(whichSetup: camerasetup?, whichField: camerafield?, value: number, duration: number): ()
declare function CameraSetupGetField(whichSetup: camerasetup?, whichField: camerafield?): number
declare function CameraSetupSetDestPosition(whichSetup: camerasetup?, x: number, y: number, duration: number): ()
declare function CameraSetupGetDestPositionLoc(whichSetup: camerasetup?): location
declare function CameraSetupGetDestPositionX(whichSetup: camerasetup?): number
declare function CameraSetupGetDestPositionY(whichSetup: camerasetup?): number
declare function CameraSetupApply(whichSetup: camerasetup?, doPan: boolean, panTimed: boolean): ()
declare function CameraSetupApplyWithZ(whichSetup: camerasetup?, zDestOffset: number): ()
declare function CameraSetupApplyForceDuration(whichSetup: camerasetup?, doPan: boolean, forceDuration: number): ()
declare function CameraSetupApplyForceDurationWithZ(whichSetup: camerasetup?, zDestOffset: number, forceDuration: number): ()
declare function BlzCameraSetupSetLabel(whichSetup: camerasetup?, label: string): ()
declare function BlzCameraSetupGetLabel(whichSetup: camerasetup?): string
declare function BlzCameraSetupSetCameraType(whichSetup: camerasetup?, cameraType: number): ()
declare function BlzCameraSetupGetCameraType(whichSetup: camerasetup?): number
declare function CameraSetTargetNoise(mag: number, velocity: number): ()
declare function CameraSetSourceNoise(mag: number, velocity: number): ()
declare function CameraSetTargetNoiseEx(mag: number, velocity: number, vertOnly: boolean): ()
declare function CameraSetSourceNoiseEx(mag: number, velocity: number, vertOnly: boolean): ()
declare function CameraSetSmoothingFactor(factor: number): ()
declare function CameraSetFocalDistance(distance: number): ()
declare function CameraSetDepthOfFieldScale(scale: number): ()
declare function SetCineFilterTexture(filename: string): ()
declare function SetCineFilterBlendMode(whichMode: blendmode?): ()
declare function SetCineFilterTexMapFlags(whichFlags: texmapflags?): ()
declare function SetCineFilterStartUV(minu: number, minv: number, maxu: number, maxv: number): ()
declare function SetCineFilterEndUV(minu: number, minv: number, maxu: number, maxv: number): ()
declare function SetCineFilterStartColor(red: number, green: number, blue: number, alpha: number): ()
declare function SetCineFilterEndColor(red: number, green: number, blue: number, alpha: number): ()
declare function SetCineFilterDuration(duration: number): ()
declare function DisplayCineFilter(flag: boolean): ()
declare function IsCineFilterDisplayed(): boolean
declare function SetCinematicScene(portraitUnitId: number, color: playercolor?, speakerTitle: string, text: string, sceneDuration: number, voiceoverDuration: number): ()
declare function EndCinematicScene(): ()
declare function ForceCinematicSubtitles(flag: boolean): ()
declare function SetCinematicAudio(cinematicAudio: boolean): ()
declare function GetCameraMargin(whichMargin: number): number
declare function EnableCameraBlocker(r: rect?, flag: boolean): ()
declare function AddCameraBlocker(where: rect?): ()
declare function GetCameraBoundMinX(): number
declare function GetCameraBoundMinY(): number
declare function GetCameraBoundMaxX(): number
declare function GetCameraBoundMaxY(): number
declare function GetCameraField(whichField: camerafield?): number
declare function GetCameraTargetPositionX(): number
declare function GetCameraTargetPositionY(): number
declare function GetCameraTargetPositionZ(): number
declare function GetCameraTargetPositionLoc(): location
declare function GetCameraEyePositionX(): number
declare function GetCameraEyePositionY(): number
declare function GetCameraEyePositionZ(): number
declare function GetCameraEyePositionLoc(): location
declare function NewSoundEnvironment(environmentName: string): ()
declare function CreateSound(fileName: string, looping: boolean, is3D: boolean, stopwhenoutofrange: boolean, fadeInRate: number, fadeOutRate: number, eaxSetting: string): sound
declare function CreateSoundFilenameWithLabel(fileName: string, looping: boolean, is3D: boolean, stopwhenoutofrange: boolean, fadeInRate: number, fadeOutRate: number, SLKEntryName: string): sound
declare function CreateSoundFromLabel(soundLabel: string, looping: boolean, is3D: boolean, stopwhenoutofrange: boolean, fadeInRate: number, fadeOutRate: number): sound
declare function CreateMIDISound(soundLabel: string, fadeInRate: number, fadeOutRate: number): sound
declare function SetSoundParamsFromLabel(soundHandle: sound?, soundLabel: string): ()
declare function SetSoundDistanceCutoff(soundHandle: sound?, cutoff: number): ()
declare function SetSoundChannel(soundHandle: sound?, channel: number): ()
declare function SetSoundVolume(soundHandle: sound?, volume: number): ()
declare function SetSoundPitch(soundHandle: sound?, pitch: number): ()
declare function SetSoundPlayPosition(soundHandle: sound?, millisecs: number): ()
declare function SetSoundDistances(soundHandle: sound?, minDist: number, maxDist: number): ()
declare function SetSoundConeAngles(soundHandle: sound?, inside: number, outside: number, outsideVolume: number): ()
declare function SetSoundConeOrientation(soundHandle: sound?, x: number, y: number, z: number): ()
declare function SetSoundPosition(soundHandle: sound?, x: number, y: number, z: number): ()
declare function SetSoundVelocity(soundHandle: sound?, x: number, y: number, z: number): ()
declare function AttachSoundToUnit(soundHandle: sound?, whichUnit: unit?): ()
declare function StartSound(soundHandle: sound?): ()
declare function StartSoundEx(soundHandle: sound?, fadeIn: boolean): ()
declare function StopSound(soundHandle: sound?, killWhenDone: boolean, fadeOut: boolean): ()
declare function KillSoundWhenDone(soundHandle: sound?): ()
declare function SetMapMusic(musicName: string, random: boolean, index: number): ()
declare function ClearMapMusic(): ()
declare function PlayMusic(musicName: string): ()
declare function PlayMusicEx(musicName: string, frommsecs: number, fadeinmsecs: number): ()
declare function StopMusic(fadeOut: boolean): ()
declare function ResumeMusic(): ()
declare function PlayThematicMusic(musicFileName: string): ()
declare function PlayThematicMusicEx(musicFileName: string, frommsecs: number): ()
declare function BlzPauseThematicMusicOnFocusLost(pause: boolean): ()
declare function EndThematicMusic(): ()
declare function SetMusicVolume(volume: number): ()
declare function SetMusicPlayPosition(millisecs: number): ()
declare function SetThematicMusicVolume(volume: number): ()
declare function BlzSetThematicMusicAbsoluteVolume(volume: number): ()
declare function SetThematicMusicPlayPosition(millisecs: number): ()
declare function SetSoundDuration(soundHandle: sound?, duration: number): ()
declare function GetSoundDuration(soundHandle: sound?): number
declare function GetSoundFileDuration(musicFileName: string): number
declare function VolumeGroupSetVolume(vgroup: volumegroup?, scale: number): ()
declare function VolumeGroupReset(): ()
declare function GetSoundIsPlaying(soundHandle: sound?): boolean
declare function GetSoundIsLoading(soundHandle: sound?): boolean
declare function RegisterStackedSound(soundHandle: sound?, byPosition: boolean, rectwidth: number, rectheight: number): ()
declare function UnregisterStackedSound(soundHandle: sound?, byPosition: boolean, rectwidth: number, rectheight: number): ()
declare function SetSoundFacialAnimationLabel(soundHandle: sound?, animationLabel: string): boolean
declare function SetSoundFacialAnimationGroupLabel(soundHandle: sound?, groupLabel: string): boolean
declare function SetSoundFacialAnimationSetFilepath(soundHandle: sound?, animationSetFilepath: string): boolean
declare function SetDialogueSpeakerNameKey(soundHandle: sound?, speakerName: string): boolean
declare function GetDialogueSpeakerNameKey(soundHandle: sound?): string
declare function SetDialogueTextKey(soundHandle: sound?, dialogueText: string): boolean
declare function GetDialogueTextKey(soundHandle: sound?): string
declare function AddWeatherEffect(where: rect?, effectID: number): weathereffect
declare function RemoveWeatherEffect(whichEffect: weathereffect?): ()
declare function EnableWeatherEffect(whichEffect: weathereffect?, enable: boolean): ()
declare function TerrainDeformCrater(x: number, y: number, radius: number, depth: number, duration: number, permanent: boolean): terraindeformation
declare function TerrainDeformRipple(x: number, y: number, radius: number, depth: number, duration: number, count: number, spaceWaves: number, timeWaves: number, radiusStartPct: number, limitNeg: boolean): terraindeformation
declare function TerrainDeformWave(x: number, y: number, dirX: number, dirY: number, distance: number, speed: number, radius: number, depth: number, trailTime: number, count: number): terraindeformation
declare function TerrainDeformRandom(x: number, y: number, radius: number, minDelta: number, maxDelta: number, duration: number, updateInterval: number): terraindeformation
declare function TerrainDeformStop(deformation: terraindeformation?, duration: number): ()
declare function TerrainDeformStopAll(): ()
declare function AddSpecialEffect(modelName: string, x: number, y: number): effect
declare function AddSpecialEffectLoc(modelName: string, where: location?): effect
declare function AddSpecialEffectTarget(modelName: string, targetWidget: widget?, attachPointName: string): effect
declare function DestroyEffect(whichEffect: effect?): ()
declare function BlzRemoveEffect(whichEffect: effect?): ()
declare function AddSpellEffect(abilityString: string, t: effecttype?, x: number, y: number): effect
declare function AddSpellEffectLoc(abilityString: string, t: effecttype?, where: location?): effect
declare function AddSpellEffectById(abilityId: number, t: effecttype?, x: number, y: number): effect
declare function AddSpellEffectByIdLoc(abilityId: number, t: effecttype?, where: location?): effect
declare function AddSpellEffectTarget(modelName: string, t: effecttype?, targetWidget: widget?, attachPoint: string): effect
declare function AddSpellEffectTargetById(abilityId: number, t: effecttype?, targetWidget: widget?, attachPoint: string): effect
declare function AddLightning(codeName: string, checkVisibility: boolean, x1: number, y1: number, x2: number, y2: number): lightning
declare function AddLightningEx(codeName: string, checkVisibility: boolean, x1: number, y1: number, z1: number, x2: number, y2: number, z2: number): lightning
declare function DestroyLightning(whichBolt: lightning?): boolean
declare function MoveLightning(whichBolt: lightning?, checkVisibility: boolean, x1: number, y1: number, x2: number, y2: number): boolean
declare function MoveLightningEx(whichBolt: lightning?, checkVisibility: boolean, x1: number, y1: number, z1: number, x2: number, y2: number, z2: number): boolean
declare function GetLightningColorA(whichBolt: lightning?): number
declare function GetLightningColorR(whichBolt: lightning?): number
declare function GetLightningColorG(whichBolt: lightning?): number
declare function GetLightningColorB(whichBolt: lightning?): number
declare function SetLightningColor(whichBolt: lightning?, r: number, g: number, b: number, a: number): boolean
declare function GetAbilityEffect(abilityString: string, t: effecttype?, index: number): string
declare function GetAbilityEffectById(abilityId: number, t: effecttype?, index: number): string
declare function GetAbilitySound(abilityString: string, t: soundtype?): string
declare function GetAbilitySoundById(abilityId: number, t: soundtype?): string
declare function GetTerrainCliffLevel(x: number, y: number): number
declare function SetWaterBaseColor(red: number, green: number, blue: number, alpha: number): ()
declare function SetHDWaterParams(red: number, green: number, blue: number, useColor: boolean, vertexDisplacement: number, minOpacity: number, maxOpacity: number, reflectivity: number, emissivity: number, edgeSoftness: number, waveStrength: number): ()
declare function SetHDWaterParamsEx(red: number, green: number, blue: number, override: boolean, vertexDisplacement: number, minOpacity: number, maxOpacity: number, reflectivity: number, emissivity: number, edgeSoftness: number, waveStrength: number, envMapStrength: number): ()
declare function BlzSetHDWaterColor(red: number, green: number, blue: number): ()
declare function BlzSetHDWaterColorOverride(override: boolean): ()
declare function BlzSetHDWaterVertexDisplacement(vertexDisplacement: number): ()
declare function BlzSetHDWaterMinOpacity(minOpacity: number): ()
declare function BlzSetHDWaterMaxOpacity(maxOpacity: number): ()
declare function BlzSetHDWaterReflectivity(reflectivity: number): ()
declare function BlzSetHDWaterEmissivity(emissivity: number): ()
declare function BlzSetHDWaterEdgeSoftness(edgeSoftness: number): ()
declare function BlzSetHDWaterWaveStrength(waveStrength: number): ()
declare function BlzSetHDWaterEnvMapStrength(envMapStrengthy: number): ()
declare function SetWaterDeforms(val: boolean): ()
declare function GetTerrainType(x: number, y: number): number
declare function GetTerrainVariance(x: number, y: number): number
declare function SetTerrainType(x: number, y: number, terrainType: number, variation: number, area: number, shape: number): ()
declare function IsTerrainPathable(x: number, y: number, t: pathingtype?): boolean
declare function BlzIsTerrainPathableEx(x: number, y: number, t: pathingtype?): boolean
declare function SetTerrainPathable(x: number, y: number, t: pathingtype?, flag: boolean): ()
declare function CreateImage(file: string, sizeX: number, sizeY: number, sizeZ: number, posX: number, posY: number, posZ: number, originX: number, originY: number, originZ: number, imageType: number): image
declare function DestroyImage(whichImage: image?): ()
declare function ShowImage(whichImage: image?, flag: boolean): ()
declare function SetImageConstantHeight(whichImage: image?, flag: boolean, height: number): ()
declare function SetImagePosition(whichImage: image?, x: number, y: number, z: number): ()
declare function SetImageColor(whichImage: image?, red: number, green: number, blue: number, alpha: number): ()
declare function SetImageRender(whichImage: image?, flag: boolean): ()
declare function SetImageRenderAlways(whichImage: image?, flag: boolean): ()
declare function SetImageAboveWater(whichImage: image?, flag: boolean, useWaterAlpha: boolean): ()
declare function SetImageType(whichImage: image?, imageType: number): ()
declare function CreateUbersplat(x: number, y: number, name: string, red: number, green: number, blue: number, alpha: number, forcePaused: boolean, noBirthTime: boolean): ubersplat
declare function DestroyUbersplat(whichSplat: ubersplat?): ()
declare function ResetUbersplat(whichSplat: ubersplat?): ()
declare function FinishUbersplat(whichSplat: ubersplat?): ()
declare function ShowUbersplat(whichSplat: ubersplat?, flag: boolean): ()
declare function SetUbersplatRender(whichSplat: ubersplat?, flag: boolean): ()
declare function SetUbersplatRenderAlways(whichSplat: ubersplat?, flag: boolean): ()
declare function SetBlight(whichPlayer: player?, x: number, y: number, radius: number, addBlight: boolean): ()
declare function SetBlightRect(whichPlayer: player?, r: rect?, addBlight: boolean): ()
declare function SetBlightPoint(whichPlayer: player?, x: number, y: number, addBlight: boolean): ()
declare function SetBlightLoc(whichPlayer: player?, whichLocation: location?, radius: number, addBlight: boolean): ()
declare function CreateBlightedGoldmine(id: player?, x: number, y: number, face: number): unit
declare function IsPointBlighted(x: number, y: number): boolean
declare function SetDoodadAnimation(x: number, y: number, radius: number, doodadID: number, nearestOnly: boolean, animName: string, animRandom: boolean): ()
declare function SetDoodadAnimationRect(r: rect?, doodadID: number, animName: string, animRandom: boolean): ()
declare function BlzSetSingleDoodadAnimation(index: number, animName: string, animRandom: boolean): ()
declare function SetDoodadColor(x: number, y: number, radius: number, doodadID: number, nearestOnly: boolean, whichColor: playercolor?): ()
declare function SetDoodadColorRect(r: rect?, doodadID: number, whichColor: playercolor?): ()
declare function BlzSetSingleDoodadColor(index: number, whichColor: playercolor?): ()
declare function BlzGetDoodadX(index: number): number
declare function BlzGetDoodadY(index: number): number
declare function BlzGetDoodadZ(index: number): number
declare function BlzGetDoodadScaleX(index: number): number
declare function BlzGetDoodadScaleY(index: number): number
declare function BlzGetDoodadScaleZ(index: number): number
declare function BlzGetDoodadIsUsingModelAxes(index: number): boolean
declare function BlzGetDoodadYaw(index: number): number
declare function BlzGetDoodadPitch(index: number): number
declare function BlzGetDoodadRoll(index: number): number
declare function BlzGetDoodadVariation(index: number): number
declare function BlzGetDoodadId(index: number): number
declare function BlzGetNumDoodads(): number
declare function StartMeleeAI(num: player?, script: string): ()
declare function StartCampaignAI(num: player?, script: string): ()
declare function CommandAI(num: player?, command: number, data: number): ()
declare function PauseCompAI(p: player?, pause: boolean): ()
declare function GetAIDifficulty(num: player?): aidifficulty
declare function RemoveGuardPosition(hUnit: unit?): ()
declare function RecycleGuardPosition(hUnit: unit?): ()
declare function RemoveAllGuardPositions(num: player?): ()
declare function Cheat(cheatStr: string): ()
declare function IsNoVictoryCheat(): boolean
declare function IsNoDefeatCheat(): boolean
declare function Preload(filename: string): ()
declare function PreloadEnd(timeout: number): ()
declare function PreloadStart(): ()
declare function PreloadRefresh(): ()
declare function PreloadEndEx(): ()
declare function PreloadGenClear(): ()
declare function PreloadGenStart(): ()
declare function PreloadGenEnd(filename: string): ()
declare function Preloader(filename: string): ()
declare function BlzHideCinematicPanels(enable: boolean): ()
declare function AutomationSetTestType(testType: string): ()
declare function AutomationTestStart(testName: string): ()
declare function AutomationTestEnd(): ()
declare function AutomationTestingFinished(): ()
declare function BlzGetTriggerPlayerMouseX(): number
declare function BlzGetTriggerPlayerMouseY(): number
declare function BlzGetTriggerPlayerMousePosition(): location
declare function BlzGetTriggerPlayerMouseButton(): mousebuttontype
declare function BlzSetAbilityTooltip(abilCode: number, tooltip: string, level: number): ()
declare function BlzSetAbilityActivatedTooltip(abilCode: number, tooltip: string, level: number): ()
declare function BlzSetAbilityExtendedTooltip(abilCode: number, extendedTooltip: string, level: number): ()
declare function BlzSetAbilityActivatedExtendedTooltip(abilCode: number, extendedTooltip: string, level: number): ()
declare function BlzSetAbilityResearchTooltip(abilCode: number, researchTooltip: string, level: number): ()
declare function BlzSetAbilityResearchExtendedTooltip(abilCode: number, researchExtendedTooltip: string, level: number): ()
declare function BlzGetAbilityTooltip(abilCode: number, level: number): string
declare function BlzGetAbilityActivatedTooltip(abilCode: number, level: number): string
declare function BlzGetAbilityExtendedTooltip(abilCode: number, level: number): string
declare function BlzGetAbilityActivatedExtendedTooltip(abilCode: number, level: number): string
declare function BlzGetAbilityResearchTooltip(abilCode: number, level: number): string
declare function BlzGetAbilityResearchExtendedTooltip(abilCode: number, level: number): string
declare function BlzSetAbilityIcon(abilCode: number, iconPath: string): ()
declare function BlzGetAbilityIcon(abilCode: number): string
declare function BlzSetAbilityActivatedIcon(abilCode: number, iconPath: string): ()
declare function BlzGetAbilityActivatedIcon(abilCode: number): string
declare function BlzGetAbilityPosX(abilCode: number): number
declare function BlzGetAbilityPosY(abilCode: number): number
declare function BlzSetAbilityPosX(abilCode: number, x: number): ()
declare function BlzSetAbilityPosY(abilCode: number, y: number): ()
declare function BlzGetAbilityActivatedPosX(abilCode: number): number
declare function BlzGetAbilityActivatedPosY(abilCode: number): number
declare function BlzSetAbilityActivatedPosX(abilCode: number, x: number): ()
declare function BlzSetAbilityActivatedPosY(abilCode: number, y: number): ()
declare function BlzGetUnitMaxHP(whichUnit: unit?): number
declare function BlzSetUnitMaxHP(whichUnit: unit?, hp: number): ()
declare function BlzGetUnitMaxMana(whichUnit: unit?): number
declare function BlzSetUnitMaxMana(whichUnit: unit?, mana: number): ()
declare function BlzSetItemName(whichItem: item?, name: string): ()
declare function BlzSetItemDescription(whichItem: item?, description: string): ()
declare function BlzGetItemDescription(whichItem: item?): string
declare function BlzSetItemTooltip(whichItem: item?, tooltip: string): ()
declare function BlzGetItemTooltip(whichItem: item?): string
declare function BlzSetItemExtendedTooltip(whichItem: item?, extendedTooltip: string): ()
declare function BlzGetItemExtendedTooltip(whichItem: item?): string
declare function BlzSetItemIconPath(whichItem: item?, iconPath: string): ()
declare function BlzGetItemIconPath(whichItem: item?): string
declare function BlzSetUnitName(whichUnit: unit?, name: string): ()
declare function BlzSetHeroProperName(whichUnit: unit?, heroProperName: string): ()
declare function BlzGetUnitBaseDamage(whichUnit: unit?, weaponIndex: number): number
declare function BlzSetUnitBaseDamage(whichUnit: unit?, baseDamage: number, weaponIndex: number): ()
declare function BlzGetUnitDiceNumber(whichUnit: unit?, weaponIndex: number): number
declare function BlzSetUnitDiceNumber(whichUnit: unit?, diceNumber: number, weaponIndex: number): ()
declare function BlzGetUnitDiceSides(whichUnit: unit?, weaponIndex: number): number
declare function BlzSetUnitDiceSides(whichUnit: unit?, diceSides: number, weaponIndex: number): ()
declare function BlzGetUnitAttackCooldown(whichUnit: unit?, weaponIndex: number): number
declare function BlzSetUnitAttackCooldown(whichUnit: unit?, cooldown: number, weaponIndex: number): ()
declare function BlzResetUnitAttack(whichUnit: unit?, weaponIndex: number): ()
declare function BlzSetSpecialEffectColorByPlayer(whichEffect: effect?, whichPlayer: player?): ()
declare function BlzSetSpecialEffectColor(whichEffect: effect?, r: number, g: number, b: number): ()
declare function BlzSetSpecialEffectAlpha(whichEffect: effect?, alpha: number): ()
declare function BlzSetSpecialEffectScale(whichEffect: effect?, scale: number): ()
declare function BlzSetSpecialEffectPosition(whichEffect: effect?, x: number, y: number, z: number): ()
declare function BlzSetSpecialEffectHeight(whichEffect: effect?, height: number): ()
declare function BlzSetSpecialEffectTimeScale(whichEffect: effect?, timeScale: number): ()
declare function BlzSetSpecialEffectTime(whichEffect: effect?, time: number): ()
declare function BlzSetSpecialEffectOrientation(whichEffect: effect?, yaw: number, pitch: number, roll: number): ()
declare function BlzSetSpecialEffectYaw(whichEffect: effect?, yaw: number): ()
declare function BlzSetSpecialEffectPitch(whichEffect: effect?, pitch: number): ()
declare function BlzSetSpecialEffectRoll(whichEffect: effect?, roll: number): ()
declare function BlzSetSpecialEffectX(whichEffect: effect?, x: number): ()
declare function BlzSetSpecialEffectY(whichEffect: effect?, y: number): ()
declare function BlzSetSpecialEffectZ(whichEffect: effect?, z: number): ()
declare function BlzSetSpecialEffectPositionLoc(whichEffect: effect?, loc: location?): ()
declare function BlzGetLocalSpecialEffectX(whichEffect: effect?): number
declare function BlzGetLocalSpecialEffectY(whichEffect: effect?): number
declare function BlzGetLocalSpecialEffectZ(whichEffect: effect?): number
declare function BlzSpecialEffectClearSubAnimations(whichEffect: effect?): ()
declare function BlzSpecialEffectRemoveSubAnimation(whichEffect: effect?, whichSubAnim: subanimtype?): ()
declare function BlzSpecialEffectAddSubAnimation(whichEffect: effect?, whichSubAnim: subanimtype?): ()
declare function BlzPlaySpecialEffect(whichEffect: effect?, whichAnim: animtype?): ()
declare function BlzPlaySpecialEffectWithTimeScale(whichEffect: effect?, whichAnim: animtype?, timeScale: number): ()
declare function BlzSetSpecialEffectAnimationBlendTime(whichEffect: effect?, blendTime: number): ()
declare function BlzQueueSpecialEffectAnimation(whichEffect: effect?, whichAnimation: string): ()
declare function BlzSetSpecialEffectAnimation(whichEffect: effect?, whichAnimation: string): ()
declare function BlzGetAnimName(whichAnim: animtype?): string
declare function BlzGetUnitArmor(whichUnit: unit?): number
declare function BlzSetUnitArmor(whichUnit: unit?, armorAmount: number): ()
declare function BlzUnitHideAbility(whichUnit: unit?, abilId: number, flag: boolean): ()
declare function BlzUnitDisableAbility(whichUnit: unit?, abilId: number, flag: boolean, hideUI: boolean): ()
declare function BlzUnitEnableAuras(whichUnit: unit?, enable: boolean, affectsUI: boolean): ()
declare function BlzUnitCancelTimedLife(whichUnit: unit?): ()
declare function BlzIsUnitSelectable(whichUnit: unit?): boolean
declare function BlzIsUnitInvulnerable(whichUnit: unit?): boolean
declare function BlzUnitInterruptAttack(whichUnit: unit?): ()
declare function BlzGetUnitCollisionSize(whichUnit: unit?): number
declare function BlzGetAbilityManaCost(abilId: number, level: number): number
declare function BlzGetAbilityCooldown(abilId: number, level: number): number
declare function BlzSetUnitAbilityCooldown(whichUnit: unit?, abilId: number, level: number, cooldown: number): ()
declare function BlzGetUnitAbilityCooldown(whichUnit: unit?, abilId: number, level: number): number
declare function BlzGetUnitAbilityCooldownRemaining(whichUnit: unit?, abilId: number): number
declare function BlzGetUnitAbilityCooldownPercent(whichUnit: unit?, abilId: number): number
declare function BlzSetUnitAbilityCooldownRemaining(whichUnit: unit?, abilId: number, duration: number): ()
declare function BlzSetUnitAbilityCooldownPercent(whichUnit: unit?, abilId: number, percent: number): ()
declare function BlzAdjustUnitAbilityCooldownRemaining(whichUnit: unit?, abilId: number, duration: number): ()
declare function BlzAdjustUnitAbilityCooldownPercent(whichUnit: unit?, abilId: number, percent: number): ()
declare function BlzEndUnitAbilityCooldown(whichUnit: unit?, abilCode: number): ()
declare function BlzStartUnitAbilityCooldown(whichUnit: unit?, abilCode: number, cooldown: number): ()
declare function BlzGetUnitAbilityManaCost(whichUnit: unit?, abilId: number, level: number): number
declare function BlzSetUnitAbilityManaCost(whichUnit: unit?, abilId: number, level: number, manaCost: number): ()
declare function BlzGetLocalUnitZ(whichUnit: unit?): number
declare function BlzDecPlayerTechResearched(whichPlayer: player?, techid: number, levels: number): ()
declare function BlzSetEventDamage(damage: number): ()
declare function BlzGetEventDamageTarget(): unit
declare function BlzGetEventAttackType(): attacktype
declare function BlzGetEventDamageType(): damagetype
declare function BlzGetEventWeaponType(): weapontype
declare function BlzSetEventAttackType(attackType: attacktype?): boolean
declare function BlzSetEventDamageType(damageType: damagetype?): boolean
declare function BlzSetEventWeaponType(weaponType: weapontype?): boolean
declare function BlzGetEventIsAttack(): boolean
declare function BlzGetUnitZ(whichUnit: unit?): number
declare function BlzEnableSelections(enableSelection: boolean, enableSelectionCircle: boolean): ()
declare function BlzIsSelectionEnabled(): boolean
declare function BlzIsSelectionCircleEnabled(): boolean
declare function BlzCameraSetupApplyForceDurationSmooth(whichSetup: camerasetup?, doPan: boolean, forcedDuration: number, easeInDuration: number, easeOutDuration: number, smoothFactor: number): ()
declare function BlzEnableTargetIndicator(enable: boolean): ()
declare function BlzIsTargetIndicatorEnabled(): boolean
declare function BlzShowTerrain(show: boolean): ()
declare function BlzShowSkyBox(show: boolean): ()
declare function BlzStartRecording(fps: number): ()
declare function BlzEndRecording(): ()
declare function BlzShowUnitTeamGlow(whichUnit: unit?, show: boolean): ()
declare function BlzGetOriginFrame(frameType: originframetype?, index: number): framehandle
declare function BlzEnableUIAutoPosition(enable: boolean): ()
declare function BlzHideOriginFrames(enable: boolean): ()
declare function BlzConvertColor(a: number, r: number, g: number, b: number): number
declare function BlzLoadTOCFile(TOCFile: string): boolean
declare function BlzCreateFrame(name: string, owner: framehandle?, priority: number, createContext: number): framehandle
declare function BlzCreateSimpleFrame(name: string, owner: framehandle?, createContext: number): framehandle
declare function BlzCreateFrameByType(typeName: string, name: string, owner: framehandle?, inherits: string, createContext: number): framehandle
declare function BlzDestroyFrame(frame: framehandle?): ()
declare function BlzFrameSetPoint(frame: framehandle?, point: framepointtype?, relative: framehandle?, relativePoint: framepointtype?, x: number, y: number): ()
declare function BlzFrameSetAbsPoint(frame: framehandle?, point: framepointtype?, x: number, y: number): ()
declare function BlzFrameClearAllPoints(frame: framehandle?): ()
declare function BlzFrameSetAllPoints(frame: framehandle?, relative: framehandle?): ()
declare function BlzFrameSetVisible(frame: framehandle?, visible: boolean): ()
declare function BlzFrameIsVisible(frame: framehandle?): boolean
declare function BlzGetFrameByName(name: string, createContext: number): framehandle
declare function BlzFrameGetName(frame: framehandle?): string
declare function BlzFrameClick(frame: framehandle?): ()
declare function BlzFrameSetText(frame: framehandle?, text: string): ()
declare function BlzFrameGetText(frame: framehandle?): string
declare function BlzFrameAddText(frame: framehandle?, text: string): ()
declare function BlzFrameSetTextSizeLimit(frame: framehandle?, size: number): ()
declare function BlzFrameGetTextSizeLimit(frame: framehandle?): number
declare function BlzFrameSetTextColor(frame: framehandle?, color: number): ()
declare function BlzFrameSetFocus(frame: framehandle?, flag: boolean): ()
declare function BlzFrameSetModel(frame: framehandle?, modelFile: string, cameraIndex: number): ()
declare function BlzFrameSetEnable(frame: framehandle?, enabled: boolean): ()
declare function BlzFrameGetEnable(frame: framehandle?): boolean
declare function BlzFrameSetAlpha(frame: framehandle?, alpha: number): ()
declare function BlzFrameGetAlpha(frame: framehandle?): number
declare function BlzFrameSetSpriteAnimate(frame: framehandle?, primaryProp: number, flags: number): ()
declare function BlzFrameSetTexture(frame: framehandle?, texFile: string, flag: number, blend: boolean): ()
declare function BlzFrameSetScale(frame: framehandle?, scale: number): ()
declare function BlzFrameSetTooltip(frame: framehandle?, tooltip: framehandle?): ()
declare function BlzFrameCageMouse(frame: framehandle?, enable: boolean): ()
declare function BlzFrameSetValue(frame: framehandle?, value: number): ()
declare function BlzFrameGetValue(frame: framehandle?): number
declare function BlzTextAreaFrameSetAutoScroll(frame: framehandle?, value: boolean): ()
declare function BlzFrameSetMinMaxValue(frame: framehandle?, minValue: number, maxValue: number): ()
declare function BlzFrameSetStepSize(frame: framehandle?, stepSize: number): ()
declare function BlzFrameSetSize(frame: framehandle?, width: number, height: number): ()
declare function BlzFrameSetVertexColor(frame: framehandle?, color: number): ()
declare function BlzFrameSetLevel(frame: framehandle?, level: number): ()
declare function BlzFrameSetParent(frame: framehandle?, parent: framehandle?): ()
declare function BlzFrameGetParent(frame: framehandle?): framehandle
declare function BlzFrameGetHeight(frame: framehandle?): number
declare function BlzFrameGetWidth(frame: framehandle?): number
declare function BlzFrameSetFont(frame: framehandle?, fileName: string, height: number, flags: number): ()
declare function BlzFrameSetTextAlignment(frame: framehandle?, vert: textaligntype?, horz: textaligntype?): ()
declare function BlzFrameGetChildrenCount(frame: framehandle?): number
declare function BlzFrameGetChild(frame: framehandle?, index: number): framehandle
declare function BlzTriggerRegisterFrameEvent(whichTrigger: trigger?, frame: framehandle?, eventId: frameeventtype?): event
declare function BlzGetTriggerFrame(): framehandle
declare function BlzGetTriggerFrameEvent(): frameeventtype
declare function BlzGetTriggerFrameValue(): number
declare function BlzGetTriggerFrameText(): string
declare function BlzTriggerRegisterPlayerSyncEvent(whichTrigger: trigger?, whichPlayer: player?, prefix: string, fromServer: boolean): event
declare function BlzSendSyncData(prefix: string, data: string): boolean
declare function BlzGetTriggerSyncPrefix(): string
declare function BlzGetTriggerSyncData(): string
declare function BlzTriggerRegisterPlayerKeyEvent(whichTrigger: trigger?, whichPlayer: player?, key: oskeytype?, metaKey: number, keyDown: boolean): event
declare function BlzGetTriggerPlayerKey(): oskeytype
declare function BlzGetTriggerPlayerMetaKey(): number
declare function BlzGetTriggerPlayerIsKeyDown(): boolean
declare function BlzIsMetaKeyPressed(metakey: number): boolean
declare function BlzIsKeyPressed(key: oskeytype?): boolean
declare function BlzIsMouseButtonPressed(mouseButtonType: mousebuttontype?): boolean
declare function BlzGetMouseScreenPosX(): number
declare function BlzGetMouseScreenPosY(): number
declare function BlzEnableCursor(enable: boolean): ()
declare function BlzSetMousePos(x: number, y: number): ()
declare function BlzGetLocalClientWidth(): number
declare function BlzGetLocalClientHeight(): number
declare function BlzIsLocalClientActive(): boolean
declare function BlzGetMouseFocusUnit(): unit
declare function BlzPixelToFrameX(pixelX: number): number
declare function BlzPixelToFrameY(pixelY: number): number
declare function BlzFrameToPixelX(frameX: number): number
declare function BlzFrameToPixelY(frameY: number): number
declare function BlzChangeMinimapTerrainTex(texFile: string): boolean
declare function BlzGetLocale(): string
declare function BlzGetSpecialEffectScale(whichEffect: effect?): number
declare function BlzSetSpecialEffectMatrixScale(whichEffect: effect?, x: number, y: number, z: number): ()
declare function BlzResetSpecialEffectMatrix(whichEffect: effect?): ()
declare function BlzGetUnitAbility(whichUnit: unit?, abilId: number): ability
declare function BlzGetUnitAbilityByIndex(whichUnit: unit?, index: number): ability
declare function BlzGetAbilityId(whichAbility: ability?): number
declare function BlzDisplayChatMessage(whichPlayer: player?, recipient: number, message: string): ()
declare function BlzPauseUnitEx(whichUnit: unit?, flag: boolean): ()
declare function BlzSetUnitFacingEx(whichUnit: unit?, facingAngle: number): ()
declare function CreateCommandButtonEffect(abilityId: number, order: string): commandbuttoneffect
declare function CreateUpgradeCommandButtonEffect(whichUprgade: number): commandbuttoneffect
declare function CreateLearnCommandButtonEffect(abilityId: number): commandbuttoneffect
declare function DestroyCommandButtonEffect(whichEffect: commandbuttoneffect?): ()
declare function BlzBitOr(x: number, y: number): number
declare function BlzBitAnd(x: number, y: number): number
declare function BlzBitXor(x: number, y: number): number
declare function BlzGetAbilityBooleanField(whichAbility: ability?, whichField: abilitybooleanfield?): boolean
declare function BlzGetAbilityIntegerField(whichAbility: ability?, whichField: abilityintegerfield?): number
declare function BlzGetAbilityRealField(whichAbility: ability?, whichField: abilityrealfield?): number
declare function BlzGetAbilityStringField(whichAbility: ability?, whichField: abilitystringfield?): string
declare function BlzGetAbilityBooleanLevelField(whichAbility: ability?, whichField: abilitybooleanlevelfield?, level: number): boolean
declare function BlzGetAbilityIntegerLevelField(whichAbility: ability?, whichField: abilityintegerlevelfield?, level: number): number
declare function BlzGetAbilityRealLevelField(whichAbility: ability?, whichField: abilityreallevelfield?, level: number): number
declare function BlzGetAbilityStringLevelField(whichAbility: ability?, whichField: abilitystringlevelfield?, level: number): string
declare function BlzGetAbilityBooleanLevelArrayField(whichAbility: ability?, whichField: abilitybooleanlevelarrayfield?, level: number, index: number): boolean
declare function BlzGetAbilityIntegerLevelArrayField(whichAbility: ability?, whichField: abilityintegerlevelarrayfield?, level: number, index: number): number
declare function BlzGetAbilityRealLevelArrayField(whichAbility: ability?, whichField: abilityreallevelarrayfield?, level: number, index: number): number
declare function BlzGetAbilityStringLevelArrayField(whichAbility: ability?, whichField: abilitystringlevelarrayfield?, level: number, index: number): string
declare function BlzSetAbilityBooleanField(whichAbility: ability?, whichField: abilitybooleanfield?, value: boolean): boolean
declare function BlzSetAbilityIntegerField(whichAbility: ability?, whichField: abilityintegerfield?, value: number): boolean
declare function BlzSetAbilityRealField(whichAbility: ability?, whichField: abilityrealfield?, value: number): boolean
declare function BlzSetAbilityStringField(whichAbility: ability?, whichField: abilitystringfield?, value: string): boolean
declare function BlzSetAbilityBooleanLevelField(whichAbility: ability?, whichField: abilitybooleanlevelfield?, level: number, value: boolean): boolean
declare function BlzSetAbilityIntegerLevelField(whichAbility: ability?, whichField: abilityintegerlevelfield?, level: number, value: number): boolean
declare function BlzSetAbilityRealLevelField(whichAbility: ability?, whichField: abilityreallevelfield?, level: number, value: number): boolean
declare function BlzSetAbilityStringLevelField(whichAbility: ability?, whichField: abilitystringlevelfield?, level: number, value: string): boolean
declare function BlzSetAbilityBooleanLevelArrayField(whichAbility: ability?, whichField: abilitybooleanlevelarrayfield?, level: number, index: number, value: boolean): boolean
declare function BlzSetAbilityIntegerLevelArrayField(whichAbility: ability?, whichField: abilityintegerlevelarrayfield?, level: number, index: number, value: number): boolean
declare function BlzSetAbilityRealLevelArrayField(whichAbility: ability?, whichField: abilityreallevelarrayfield?, level: number, index: number, value: number): boolean
declare function BlzSetAbilityStringLevelArrayField(whichAbility: ability?, whichField: abilitystringlevelarrayfield?, level: number, index: number, value: string): boolean
declare function BlzAddAbilityBooleanLevelArrayField(whichAbility: ability?, whichField: abilitybooleanlevelarrayfield?, level: number, value: boolean): boolean
declare function BlzAddAbilityIntegerLevelArrayField(whichAbility: ability?, whichField: abilityintegerlevelarrayfield?, level: number, value: number): boolean
declare function BlzAddAbilityRealLevelArrayField(whichAbility: ability?, whichField: abilityreallevelarrayfield?, level: number, value: number): boolean
declare function BlzAddAbilityStringLevelArrayField(whichAbility: ability?, whichField: abilitystringlevelarrayfield?, level: number, value: string): boolean
declare function BlzRemoveAbilityBooleanLevelArrayField(whichAbility: ability?, whichField: abilitybooleanlevelarrayfield?, level: number, value: boolean): boolean
declare function BlzRemoveAbilityIntegerLevelArrayField(whichAbility: ability?, whichField: abilityintegerlevelarrayfield?, level: number, value: number): boolean
declare function BlzRemoveAbilityRealLevelArrayField(whichAbility: ability?, whichField: abilityreallevelarrayfield?, level: number, value: number): boolean
declare function BlzRemoveAbilityStringLevelArrayField(whichAbility: ability?, whichField: abilitystringlevelarrayfield?, level: number, value: string): boolean
declare function BlzGetItemAbilityByIndex(whichItem: item?, index: number): ability
declare function BlzGetItemAbility(whichItem: item?, abilCode: number): ability
declare function BlzItemAddAbility(whichItem: item?, abilCode: number): boolean
declare function BlzGetItemBooleanField(whichItem: item?, whichField: itembooleanfield?): boolean
declare function BlzGetItemIntegerField(whichItem: item?, whichField: itemintegerfield?): number
declare function BlzGetItemRealField(whichItem: item?, whichField: itemrealfield?): number
declare function BlzGetItemStringField(whichItem: item?, whichField: itemstringfield?): string
declare function BlzSetItemBooleanField(whichItem: item?, whichField: itembooleanfield?, value: boolean): boolean
declare function BlzSetItemIntegerField(whichItem: item?, whichField: itemintegerfield?, value: number): boolean
declare function BlzSetItemRealField(whichItem: item?, whichField: itemrealfield?, value: number): boolean
declare function BlzSetItemStringField(whichItem: item?, whichField: itemstringfield?, value: string): boolean
declare function BlzItemRemoveAbility(whichItem: item?, abilCode: number): boolean
declare function BlzGetUnitBooleanField(whichUnit: unit?, whichField: unitbooleanfield?): boolean
declare function BlzGetUnitIntegerField(whichUnit: unit?, whichField: unitintegerfield?): number
declare function BlzGetUnitRealField(whichUnit: unit?, whichField: unitrealfield?): number
declare function BlzGetUnitStringField(whichUnit: unit?, whichField: unitstringfield?): string
declare function BlzSetUnitBooleanField(whichUnit: unit?, whichField: unitbooleanfield?, value: boolean): boolean
declare function BlzSetUnitIntegerField(whichUnit: unit?, whichField: unitintegerfield?, value: number): boolean
declare function BlzSetUnitRealField(whichUnit: unit?, whichField: unitrealfield?, value: number): boolean
declare function BlzSetUnitStringField(whichUnit: unit?, whichField: unitstringfield?, value: string): boolean
declare function BlzGetUnitWeaponBooleanField(whichUnit: unit?, whichField: unitweaponbooleanfield?, index: number): boolean
declare function BlzGetUnitWeaponIntegerField(whichUnit: unit?, whichField: unitweaponintegerfield?, index: number): number
declare function BlzGetUnitWeaponRealField(whichUnit: unit?, whichField: unitweaponrealfield?, index: number): number
declare function BlzGetUnitWeaponStringField(whichUnit: unit?, whichField: unitweaponstringfield?, index: number): string
declare function BlzSetUnitWeaponBooleanField(whichUnit: unit?, whichField: unitweaponbooleanfield?, index: number, value: boolean): boolean
declare function BlzSetUnitWeaponIntegerField(whichUnit: unit?, whichField: unitweaponintegerfield?, index: number, value: number): boolean
declare function BlzSetUnitWeaponRealField(whichUnit: unit?, whichField: unitweaponrealfield?, index: number, value: number): boolean
declare function BlzSetUnitWeaponStringField(whichUnit: unit?, whichField: unitweaponstringfield?, index: number, value: string): boolean
declare function BlzGetUnitSkin(whichUnit: unit?): number
declare function BlzGetItemSkin(whichItem: item?): number
declare function BlzSetUnitSkin(whichUnit: unit?, skinId: number): ()
declare function BlzSetItemSkin(whichItem: item?, skinId: number): ()
declare function BlzCreateItemWithSkin(itemid: number, x: number, y: number, skinId: number): item
declare function BlzCreateUnitWithSkin(id: player?, unitid: number, x: number, y: number, face: number, skinId: number): unit
declare function BlzCreateDestructableWithSkin(objectid: number, x: number, y: number, face: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDestructableZWithSkin(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDeadDestructableWithSkin(objectid: number, x: number, y: number, face: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDeadDestructableZWithSkin(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number, skinId: number): destructable
declare function BlzGetPlayerTownHallCount(whichPlayer: player?): number
declare function BlzQueueImmediateOrderById(whichUnit: unit?, order: number): boolean
declare function BlzQueuePointOrderById(whichUnit: unit?, order: number, x: number, y: number): boolean
declare function BlzQueueTargetOrderById(whichUnit: unit?, order: number, targetWidget: widget?): boolean
declare function BlzQueueInstantPointOrderById(whichUnit: unit?, order: number, x: number, y: number, instantTargetWidget: widget?): boolean
declare function BlzQueueInstantTargetOrderById(whichUnit: unit?, order: number, targetWidget: widget?, instantTargetWidget: widget?): boolean
declare function BlzQueueBuildOrderById(whichPeon: unit?, unitId: number, x: number, y: number): boolean
declare function BlzQueueNeutralImmediateOrderById(forWhichPlayer: player?, neutralStructure: unit?, unitId: number): boolean
declare function BlzQueueNeutralPointOrderById(forWhichPlayer: player?, neutralStructure: unit?, unitId: number, x: number, y: number): boolean
declare function BlzQueueNeutralTargetOrderById(forWhichPlayer: player?, neutralStructure: unit?, unitId: number, target: widget?): boolean
declare function BlzGetUnitOrderCount(whichUnit: unit?): number
declare function BlzUnitClearOrders(whichUnit: unit?, onlyQueued: boolean): ()
declare function BlzUnitForceStopOrder(whichUnit: unit?, clearQueue: boolean): ()
declare function BlzCreateDestructablePitchRoll(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number): destructable
declare function BlzCreateDestructableZPitchRoll(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number): destructable
declare function BlzCreateDeadDestructablePitchRoll(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number): destructable
declare function BlzCreateDeadDestructableZPitchRoll(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number): destructable
declare function BlzCreateDestructableWithSkinPitchRoll(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDestructableZWithSkinPitchRoll(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDeadDestructableWithSkinPitchRoll(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDeadDestructableZWithSkinPitchRoll(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number): destructable
declare function BlzCreateDestructableWithColor(objectid: number, x: number, y: number, face: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDestructableZWithColor(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableWithColor(objectid: number, x: number, y: number, face: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableZWithColor(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDestructableWithSkinColor(objectid: number, x: number, y: number, face: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDestructableZWithSkinColor(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableWithSkinColor(objectid: number, x: number, y: number, face: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableZWithSkinColor(objectid: number, x: number, y: number, z: number, face: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDestructablePitchRollWithColor(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDestructableZPitchRollWithColor(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructablePitchRollWithColor(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableZPitchRollWithColor(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number, color: playercolor?): destructable
declare function BlzCreateDestructableWithSkinPitchRollColor(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDestructableZWithSkinPitchRollColor(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableWithSkinPitchRollColor(objectid: number, x: number, y: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function BlzCreateDeadDestructableZWithSkinPitchRollColor(objectid: number, x: number, y: number, z: number, face: number, roll: number, pitch: number, scale: number, variation: number, skinId: number, color: playercolor?): destructable
declare function SetDestructableVertexColor(whichDestructable: destructable?, red: number, green: number, blue: number, alpha: number): ()
