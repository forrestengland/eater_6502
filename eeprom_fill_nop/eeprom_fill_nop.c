#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>

#define FILE_SIZE 32768
#define FILL_VALUE 0xEA

const char code[] = {
  // make port b outputs
  0xa9, 0xff, // lda 0xff
  0x8d, 0x02, 0x60, // sta 0x6002
  // write to register b
  0xa9, 0x55, // lda 0x55
  0x8d, 0x00, 0x60, // sta 0x6000
  // alternate leds
  0xa9, 0xaa, // lda 0xaa
  0x8d, 0x00, 0x60, // sta 0x6000
  // jump back
  0x4c, 0x05, 0x80, // jmp 0x8005
};

int main() {
    FILE *file;
    char buffer[FILE_SIZE];
    size_t written_bytes;

    // Open the file in binary write mode
    file = fopen("output.bin", "wb");
    if (file == NULL) {
        fprintf(stderr, "Error opening file: %s\n", strerror(errno));
        return EXIT_FAILURE;
    }

    // Fill the buffer with the desired byte value (0xEA)
    memset(buffer, FILL_VALUE, FILE_SIZE);
    // tell the processor to start executing at 0x0000 in the rom on
    // startup
    //    buffer[0x0000] = 0xa9;
    //    buffer[0x0001] = 0x42; // lda 0x42
    //    buffer[0x0002] = 0x8d;
    //    buffer[0x0003] = 0x00;
    //    buffer[0x0004] = 0x60; // sta 0x6000
    for (int i=0; i<sizeof(code); i++) {
      buffer[i] = code[i];
    }
				       
      
    buffer[0x7ffc] = 0x00;
    buffer[0x7ffd] = 0x80;

    size_t bytes_to_write = FILE_SIZE;

    written_bytes = fwrite(buffer, 1, bytes_to_write, file);
    if (written_bytes != bytes_to_write) {
      fprintf(stderr, "Error writing to file: %s\n", strerror(errno));
      fclose(file);
      return EXIT_FAILURE;
    }

    // Close the file
    fclose(file);

    printf("Successfully wrote %zu bytes to output.bin\n", written_bytes);

    return EXIT_SUCCESS;
}
