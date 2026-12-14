extends Node

# Grupos (Group)
const PLAYER_GROUP: String = "Player"
const PLAYER_BODY_GROUP: String = "Player_Body"
const PLAYER_STREAK_GROUP: String = "Player_Streak"

const BOSS_GROUP: String = "Boss"
const ENEMY_GROUP: String = "Enemy"
const STRUCTURE_GROUP: String = "Structure"
const SPAWNER_GROUP: String = "Spawner"
const CAMERA_GROUP: String = "Camera"

# Camadas de Física (Physics Layers)
const WALL_LAYER: String = "WALL"
const PLAYER_COLLISION_LAYER: String = "PLAYER_COLLISION"
const PLAYER_HITBOX_LAYER: String = "PLAYER_HITBOX"
const ENEMY_COLLISION_LAYER: String = "ENEMY_COLLISION"
const ENEMY_HITBOX_LAYER: String = "ENEMY_HITBOX"
const ENEMY_HURTBOX_LAYER: String = "ENEMY_HURTBOX"
const STRUCTURE_COLLISION_LAYER: String = "STRUCTURE_COLLISION"

#BALL TYPES
enum ball_types {
	FIRE_BALL,
	LIGHTNING_BALL
}

#SPECIAL TYPES
enum special_types {
	FIRE_TRAIL,
	LIGHTNING_TESLA
}

# BGM
const BGM_MAIN_MUSIC = preload("uid://bxi3nml8e7c3u")

# SFX
const SFX_FLIPPER_WEAK_IMPACT = preload("uid://cf668cp68vqoh")
const SFX_FLIPPER_HEAVY_IMPACT = preload("uid://c6ufj66xwf5hp")

const SFX_POINT_UP = preload("uid://28tunui8pf2h")

const SFX_WALL_COLLISION = preload("uid://bytw8pqgovtjc")
const SFX_BUMPER_COLLISION = preload("uid://0u7t0xeti7y8")

const SFX_SPECIAL_PRESSED = preload("uid://dpqg8rtl32ltv")
