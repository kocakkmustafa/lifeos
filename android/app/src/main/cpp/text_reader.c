// L2-065: reads the lines of a picture with Tesseract (Tesseract4Android).
//
// The library's own Java class opens the language data by path only. The
// process that reads (ImageTextService) has no folder of its own, so the data
// is handed over in memory here. Nothing is opened, written, kept or logged.
#include <android/bitmap.h>
#include <dlfcn.h>
#include <jni.h>
#include <stdint.h>
#include <string.h>

// The few functions used here, as in tesseract/capi.h of the version that
// app/build.gradle.kts pins. The package of the library holds no headers.
typedef struct TessBaseAPI TessBaseAPI;
static TessBaseAPI *(*create)(void);
static void (*destroy)(TessBaseAPI *);
static int (*init)(TessBaseAPI *, const char *data, int size, const char *language, int mode, char **configs,
                   int configs_size, char **vars, char **values, size_t vars_size, int only_non_debug);
static void (*set_layout)(TessBaseAPI *, int mode);
static void (*set_image)(TessBaseAPI *, const unsigned char *, int width, int height, int bytes_per_pixel, int bytes_per_line);
static char *(*text_of)(TessBaseAPI *);
static void (*free_text)(const char *);

enum { LSTM_ONLY = 1, ONE_BLOCK = 6 };

static int load(void) {
  static int state = 0; // only the reading thread comes here
  if (state != 0) return state > 0;
  state = -1;
  void *lib = dlopen("libtesseract.so", RTLD_NOW);
  if (lib == NULL) return 0;
#define FIND(to, name) \
  if ((*(void **)&to = dlsym(lib, name)) == NULL) return 0
  FIND(create, "TessBaseAPICreate");
  FIND(destroy, "TessBaseAPIDelete");
  FIND(init, "TessBaseAPIInit5");
  FIND(set_layout, "TessBaseAPISetPageSegMode");
  FIND(set_image, "TessBaseAPISetImage");
  FIND(text_of, "TessBaseAPIGetUTF8Text");
  FIND(free_text, "TessDeleteText");
#undef FIND
  state = 1;
  return 1;
}

// 0: this phone cannot read (no library for it, or data it does not take).
JNIEXPORT jlong JNICALL
Java_com_mustafakaankocak_lifeos_TextReader_open(JNIEnv *env, jobject self, jobject model, jstring name) {
  (void)self;
  if (!load()) return 0;
  const char *data = (*env)->GetDirectBufferAddress(env, model);
  jlong size = (*env)->GetDirectBufferCapacity(env, model);
  if (data == NULL || size <= 0 || size > INT32_MAX) return 0;
  const char *language = (*env)->GetStringUTFChars(env, name, NULL);
  if (language == NULL) return 0;
  TessBaseAPI *reader = create();
  int refused = init(reader, data, (int)size, language, LSTM_ONLY, NULL, 0, NULL, NULL, 0, 0);
  (*env)->ReleaseStringUTFChars(env, name, language);
  if (refused) {
    destroy(reader);
    return 0;
  }
  // One block: the two columns of a receipt ("TOTAL", "245.90") stay one line.
  set_layout(reader, ONE_BLOCK);
  return (jlong)(intptr_t)reader;
}

// The text as UTF-8, one line of the picture per line; null when it failed.
JNIEXPORT jbyteArray JNICALL
Java_com_mustafakaankocak_lifeos_TextReader_text(JNIEnv *env, jobject self, jlong handle, jobject bitmap) {
  (void)self;
  TessBaseAPI *reader = (TessBaseAPI *)(intptr_t)handle;
  AndroidBitmapInfo info;
  void *pixels;
  if (AndroidBitmap_getInfo(env, bitmap, &info) < 0 || info.format != ANDROID_BITMAP_FORMAT_RGBA_8888) return NULL;
  if (AndroidBitmap_lockPixels(env, bitmap, &pixels) < 0) return NULL;
  set_image(reader, pixels, (int)info.width, (int)info.height, 4, (int)info.stride); // copies the pixels
  AndroidBitmap_unlockPixels(env, bitmap);
  char *text = text_of(reader);
  if (text == NULL) return NULL;
  jsize length = (jsize)strlen(text);
  jbyteArray answer = (*env)->NewByteArray(env, length);
  if (answer != NULL) (*env)->SetByteArrayRegion(env, answer, 0, length, (const jbyte *)text);
  free_text(text);
  return answer;
}

JNIEXPORT void JNICALL
Java_com_mustafakaankocak_lifeos_TextReader_close(JNIEnv *env, jobject self, jlong handle) {
  (void)env;
  (void)self;
  destroy((TessBaseAPI *)(intptr_t)handle);
}
