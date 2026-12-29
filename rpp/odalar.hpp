/* rainpack yazdi, degistirme: sonraki derleme yeniden yazar.

       odalarDll odalar;
       if (!odalar.open("odalar.dll")) puts(odalar.error());
       odalar.odalar_start(...);
       if (odalar.error()) puts(odalar.error());
*/
#pragma once
#include <stdint.h>
#include <string>
#ifdef _WIN32
/* The same as in windows.h, without its macros like `near` and `min`. */
#ifdef _WIN64
typedef long long (__stdcall *rpp_found)();
#else
typedef int (__stdcall *rpp_found)();
#endif
extern "C" {
__declspec(dllimport) struct HINSTANCE__ *__stdcall LoadLibraryW(const wchar_t *);
__declspec(dllimport) rpp_found __stdcall GetProcAddress(struct HINSTANCE__ *, const char *);
__declspec(dllimport) int __stdcall MultiByteToWideChar(unsigned int, unsigned long, const char *, int, wchar_t *, int);
}
#else
#include <dlfcn.h>
#endif


struct odalarDll {
    /* Son cagrinin hatasi, yoksa nullptr. */
    const char *error() const { return rpp_bad ? rpp_text.c_str() : nullptr; }
    void odalar_start(const char *name) { if (!rpp_odalar_start) return; rpp_odalar_start(name); this->rpp_check(); }
    void odalar_stop() { if (!rpp_odalar_stop) return; rpp_odalar_stop(); this->rpp_check(); }
    int odalar_frame(float dt) { if (!rpp_odalar_frame) return {}; auto rpp_out = rpp_odalar_frame(dt); this->rpp_check(); return rpp_out; }
    void odalar_set(const char *key, float number) { if (!rpp_odalar_set) return; rpp_odalar_set(key, number); this->rpp_check(); }
    float odalar_get(const char *key) { if (!rpp_odalar_get) return {}; auto rpp_out = rpp_odalar_get(key); this->rpp_check(); return rpp_out; }
    void odalar_text(const char *key, const char *text) { if (!rpp_odalar_text) return; rpp_odalar_text(key, text); this->rpp_check(); }
    bool odalar_save(const char *a) { if (!rpp_odalar_save) return {}; auto rpp_out = rpp_odalar_save(a); this->rpp_check(); return rpp_out; }
    bool odalar_load(const char *a) { if (!rpp_odalar_load) return {}; auto rpp_out = rpp_odalar_load(a); this->rpp_check(); return rpp_out; }
    int odalar_tune_count() { if (!rpp_odalar_tune_count) return {}; auto rpp_out = rpp_odalar_tune_count(); return rpp_out; }
    const char *odalar_tune_name(int a) { if (!rpp_odalar_tune_name) return {}; auto rpp_out = rpp_odalar_tune_name(a); return rpp_out; }
    int odalar_tune_kind(int a) { if (!rpp_odalar_tune_kind) return {}; auto rpp_out = rpp_odalar_tune_kind(a); return rpp_out; }
    double odalar_tune_min(int a) { if (!rpp_odalar_tune_min) return {}; auto rpp_out = rpp_odalar_tune_min(a); return rpp_out; }
    double odalar_tune_max(int a) { if (!rpp_odalar_tune_max) return {}; auto rpp_out = rpp_odalar_tune_max(a); return rpp_out; }
    double odalar_tune_get(int a) { if (!rpp_odalar_tune_get) return {}; auto rpp_out = rpp_odalar_tune_get(a); return rpp_out; }
    void odalar_tune_set(int a, double b) { if (!rpp_odalar_tune_set) return; rpp_odalar_tune_set(a, b); }
    const char *odalar_error_file() { if (!rpp_odalar_error_file) return {}; auto rpp_out = rpp_odalar_error_file(); return rpp_out; }
    int odalar_error_line() { if (!rpp_odalar_error_line) return {}; auto rpp_out = rpp_odalar_error_line(); return rpp_out; }
    void odalar_on_error(void (*f)(const char *text, const char *file, int line)) { if (!rpp_odalar_on_error) return; rpp_odalar_on_error(f); }

    /* false ise sebebi `error` verir. Kutuphane program bitene kadar yuklu kalir. */
    bool open(const char *path) {
        rpp_bad = true;
        rpp_text = std::string(path) + ": yuklenemedi";
#ifdef _WIN32
        wchar_t wide[1024];
        if (!MultiByteToWideChar(65001, 0, path, -1, wide, 1024)) return false;
        auto lib = LoadLibraryW(wide);
        auto find = [&](const char *name) { return reinterpret_cast<void *>(GetProcAddress(lib, name)); };
#else
        void *lib = dlopen(path, RTLD_NOW | RTLD_LOCAL);
        auto find = [&](const char *name) { return dlsym(lib, name); };
#endif
        if (!lib) return false;
        std::string missing;
        if (!(rpp_odalar_start = reinterpret_cast<decltype(rpp_odalar_start)>(find("odalar_start")))) missing += " odalar_start";
        if (!(rpp_odalar_stop = reinterpret_cast<decltype(rpp_odalar_stop)>(find("odalar_stop")))) missing += " odalar_stop";
        if (!(rpp_odalar_frame = reinterpret_cast<decltype(rpp_odalar_frame)>(find("odalar_frame")))) missing += " odalar_frame";
        if (!(rpp_odalar_set = reinterpret_cast<decltype(rpp_odalar_set)>(find("odalar_set")))) missing += " odalar_set";
        if (!(rpp_odalar_get = reinterpret_cast<decltype(rpp_odalar_get)>(find("odalar_get")))) missing += " odalar_get";
        if (!(rpp_odalar_text = reinterpret_cast<decltype(rpp_odalar_text)>(find("odalar_text")))) missing += " odalar_text";
        if (!(rpp_odalar_save = reinterpret_cast<decltype(rpp_odalar_save)>(find("odalar_save")))) missing += " odalar_save";
        if (!(rpp_odalar_load = reinterpret_cast<decltype(rpp_odalar_load)>(find("odalar_load")))) missing += " odalar_load";
        if (!(rpp_odalar_tune_count = reinterpret_cast<decltype(rpp_odalar_tune_count)>(find("odalar_tune_count")))) missing += " odalar_tune_count";
        if (!(rpp_odalar_tune_name = reinterpret_cast<decltype(rpp_odalar_tune_name)>(find("odalar_tune_name")))) missing += " odalar_tune_name";
        if (!(rpp_odalar_tune_kind = reinterpret_cast<decltype(rpp_odalar_tune_kind)>(find("odalar_tune_kind")))) missing += " odalar_tune_kind";
        if (!(rpp_odalar_tune_min = reinterpret_cast<decltype(rpp_odalar_tune_min)>(find("odalar_tune_min")))) missing += " odalar_tune_min";
        if (!(rpp_odalar_tune_max = reinterpret_cast<decltype(rpp_odalar_tune_max)>(find("odalar_tune_max")))) missing += " odalar_tune_max";
        if (!(rpp_odalar_tune_get = reinterpret_cast<decltype(rpp_odalar_tune_get)>(find("odalar_tune_get")))) missing += " odalar_tune_get";
        if (!(rpp_odalar_tune_set = reinterpret_cast<decltype(rpp_odalar_tune_set)>(find("odalar_tune_set")))) missing += " odalar_tune_set";
        if (!(rpp_odalar_error_file = reinterpret_cast<decltype(rpp_odalar_error_file)>(find("odalar_error_file")))) missing += " odalar_error_file";
        if (!(rpp_odalar_error_line = reinterpret_cast<decltype(rpp_odalar_error_line)>(find("odalar_error_line")))) missing += " odalar_error_line";
        if (!(rpp_odalar_on_error = reinterpret_cast<decltype(rpp_odalar_on_error)>(find("odalar_on_error")))) missing += " odalar_on_error";
        if (!(rpp_odalar_error = reinterpret_cast<decltype(rpp_odalar_error)>(find("odalar_error")))) missing += " odalar_error";
        if (!missing.empty()) { rpp_text = std::string(path) + ": yeniden derle, icinde yok:" + missing; return false; }
        rpp_bad = false;
        return true;
    }

private:
    void rpp_check() {
        const char *e = rpp_odalar_error();
        rpp_bad = e != nullptr;
        if (e) rpp_text = e;
    }
    bool rpp_bad = false;
    std::string rpp_text;
    void (*rpp_odalar_start)(const char *name) = nullptr;
    void (*rpp_odalar_stop)() = nullptr;
    int (*rpp_odalar_frame)(float dt) = nullptr;
    void (*rpp_odalar_set)(const char *key, float number) = nullptr;
    float (*rpp_odalar_get)(const char *key) = nullptr;
    void (*rpp_odalar_text)(const char *key, const char *text) = nullptr;
    bool (*rpp_odalar_save)(const char *a) = nullptr;
    bool (*rpp_odalar_load)(const char *a) = nullptr;
    int (*rpp_odalar_tune_count)() = nullptr;
    const char *(*rpp_odalar_tune_name)(int a) = nullptr;
    int (*rpp_odalar_tune_kind)(int a) = nullptr;
    double (*rpp_odalar_tune_min)(int a) = nullptr;
    double (*rpp_odalar_tune_max)(int a) = nullptr;
    double (*rpp_odalar_tune_get)(int a) = nullptr;
    void (*rpp_odalar_tune_set)(int a, double b) = nullptr;
    const char *(*rpp_odalar_error_file)() = nullptr;
    int (*rpp_odalar_error_line)() = nullptr;
    void (*rpp_odalar_on_error)(void (*)(const char *, const char *, int)) = nullptr;
    const char *(*rpp_odalar_error)() = nullptr;
};
