/* rainpack yazdı, değiştirme: sonraki derleme yeniden yazar. */
#pragma once
#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

void odalar_start(const char *name);
void odalar_stop(void);
int odalar_frame(float dt);
void odalar_set(const char *key, float number);
float odalar_get(const char *key);
void odalar_text(const char *key, const char *text);

/* Son çağrıda çıkan hata, yoksa NULL: "main.rpp:12: sıfıra bölme". */
const char *odalar_error(void);
const char *odalar_error_file(void);
int odalar_error_line(void);
/* Her hatada çağrılır. Verilmezse hatalar ekrana yazılır. */
void odalar_on_error(void (*f)(const char *text, const char *file, int line));

/* save, load: butun `save` degiskenleri. Dosya daha yoksa load false verir.
   tune: `tune` degiskenleri, 0'dan count - 1'e kadar. kind: 0 ondalikli, 1 tam sayi, 2 bool. Aralik yazilmamissa min ve max 0. */
bool odalar_save(const char *file);
bool odalar_load(const char *file);
int odalar_tune_count(void);
const char *odalar_tune_name(int i);
int odalar_tune_kind(int i);
double odalar_tune_min(int i);
double odalar_tune_max(int i);
double odalar_tune_get(int i);
void odalar_tune_set(int i, double value);

#ifdef __cplusplus
}
#endif
