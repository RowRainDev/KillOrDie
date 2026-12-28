/* What the engine offers to code written in R++. Plain C, because R++ reads this file itself (pack c "motor.h").
   The functions live in the exe: src/Unloved/Rpp/RppBridge.cpp. Matrices are column by column, like glm. */
#pragma once
#include <stdbool.h>

#ifndef MOTOR_API
#define MOTOR_API
#endif

#ifdef __cplusplus
extern "C" {
#endif

/* Letters and digits have their ASCII number */
#define MOTOR_KEY_A 65
#define MOTOR_KEY_D 68
#define MOTOR_KEY_E 69
#define MOTOR_KEY_F 70
#define MOTOR_KEY_Q 81

typedef struct { float x, y, z; } Vec3;
typedef struct { float m[16]; } Mat4;

MOTOR_API bool motor_key_pressed(int key);
MOTOR_API bool motor_key_down(int key);
MOTOR_API bool motor_mouse_down(void);
MOTOR_API float motor_mouse_x(void);           /* Moved since the last frame */
MOTOR_API float motor_mouse_y(void);
MOTOR_API float motor_mouse_sensitivity(void); /* From the settings */

MOTOR_API float motor_random(float from, float to);
MOTOR_API void motor_sound(const char* file, float volume, float frequency);
MOTOR_API void motor_noise(Vec3 position, float radius); /* People hear it */
MOTOR_API void motor_model(const char* name, Mat4 matrix, Mat4 previous);
MOTOR_API int motor_material(const char* name);
MOTOR_API void motor_model_with(const char* name, Mat4 matrix, Mat4 previous, int material, Vec3 glow); /* Material -1: its own */

/* ---- For the code of a game, together with its Lua script ---- */

MOTOR_API void motor_prop(const char* name, Vec3 position, float yaw, float pitch, float roll); /* Like nesne_koy, in degrees */
MOTOR_API void motor_prop_glow(const char* name, Vec3 color);                                  /* nesne_parla */
MOTOR_API void motor_text(const char* text, float seconds);                                    /* yazi. ASCII only */
MOTOR_API void motor_loop(const char* name, const char* file, float volume);                   /* A sound that goes on until it is stopped. The name is yours */
MOTOR_API void motor_loop_volume(const char* name, float volume);
MOTOR_API void motor_loop_stop(const char* name, float fadeSeconds);

/* ---- The killer (killer.rpp) ---- */

typedef struct {
    float sightDistance, sightAngle; /* Metres, degrees to each side */
    float feelDistance;
    float calmDown;
    float reaction;
    float walkSpeed, chaseSpeed;     /* 1 is what the chapter asks for */
    float knowsFor, givesUpAfter, calmTime;
} KillerRules;

typedef struct {
    float distance, angle;  /* Metres, degrees */
    float light;            /* On the player, 0 to 1 */
    float sharpness;
    bool crouching, flashlight, moving;
} KillerGlance;

typedef struct {
    int places, shots, hides;
    Vec3 favourite;
    float weight;
} KillerLearned;

typedef struct {
    Vec3 position, eye;
    Vec3 lastSeen, velocity; /* Of the player, as far as he knows */
    Vec3 centre;             /* Of the search */
    Vec3 player;             /* Only to stay away from them after a search */
    Vec3 errandPlace;
    float sinceTrace, calmTime, patience;
    float walkSpeed, chaseSpeed;
    int guesses, searchesLeft, routeIndex;
    bool searching, hasErrand;
} KillerMind;

#define KILLER_STAYS 0
#define KILLER_GOES 1
#define KILLER_PEEPS 2 /* motor_peephole has sent him there */

typedef struct {
    int what;
    Vec3 place;
    float speed;
    bool remember; /* As a place he has checked during this search */
    KillerMind mind;
} KillerChoice;

typedef struct { bool found; Vec3 place; } KillerSpot;

/* About the one who is thinking */
MOTOR_API int motor_route_count(void);
MOTOR_API Vec3 motor_route_place(int index);
MOTOR_API float motor_route_seen(int index); /* Seconds since he was there */
MOTOR_API float motor_route_rest(int index); /* Above 0: can't be reached for now */
MOTOR_API int motor_checked_count(void);
MOTOR_API Vec3 motor_checked_place(int index);
MOTOR_API bool motor_peephole(Vec3 lastSeen); /* Goes to look through a hole near this place */

MOTOR_API int motor_hiding_count(void);
MOTOR_API Vec3 motor_hiding_place(int index);
MOTOR_API int motor_stairs_count(void);
MOTOR_API Vec3 motor_stairs_bottom(int index);
MOTOR_API Vec3 motor_stairs_top(int index);
MOTOR_API bool motor_sees(Vec3 eye, Vec3 point);        /* Walls, doors and furniture hide it */
MOTOR_API bool motor_same_room(Vec3 from, Vec3 to);
MOTOR_API bool motor_way_is_clear(Vec3 from, Vec3 to);
MOTOR_API KillerSpot motor_stand(Vec3 wanted);

#ifdef __cplusplus
}
#endif
