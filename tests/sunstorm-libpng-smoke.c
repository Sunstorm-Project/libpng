#include <stdio.h>
#include <string.h>
#include <png.h>

int main(void)
{
    png_image image;
    const unsigned char input[] = {0x11, 0x22, 0x33, 0xff};
    unsigned char encoded[1024];
    unsigned char output[sizeof input];
    png_alloc_size_t size = sizeof encoded;

    memset(&image, 0, sizeof image);
    image.version = PNG_IMAGE_VERSION;
    image.width = 1;
    image.height = 1;
    image.format = PNG_FORMAT_RGBA;
    if (strcmp(png_get_libpng_ver(NULL), "1.6.59") != 0 ||
        !png_image_write_to_memory(&image, encoded, &size, 0, input, 0, NULL))
        return 1;
    png_image_free(&image);
    memset(&image, 0, sizeof image);
    image.version = PNG_IMAGE_VERSION;
    if (!png_image_begin_read_from_memory(&image, encoded, size) ||
        image.width != 1 || image.height != 1)
        return 1;
    image.format = PNG_FORMAT_RGBA;
    if (!png_image_finish_read(&image, NULL, output, 0, NULL) ||
        memcmp(input, output, sizeof input) != 0)
        return 1;
    png_image_free(&image);
    puts("PASS: libpng 1.6.59 RGBA round trip");
    return 0;
}
