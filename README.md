# Tetris firmware (AArch64 ASM) for QEMU mach-virt

Русская версия: [README.ru.md](README.ru.md)

Bare-metal Tetris written in AArch64 assembly. It runs on QEMU `virt` machine and uses the PL011 UART for input and output.

## Build

Install an AArch64 bare-metal toolchain (for example `aarch64-none-elf-gcc`) and QEMU for AArch64.

```sh
make
```

This produces `build/tetris.elf` and `build/tetris.bin`.

If your toolchain has a different prefix:

```sh
make CROSS=aarch64-linux-gnu-
```

## Run

```sh
qemu-system-aarch64 -machine virt -cpu cortex-a57 -m 128 \
  -kernel build/tetris.elf -nographic \
  -semihosting-config enable=on,target=native
```

## Controls

- `a` / `d`: move left / right
- `w`: rotate
- `s`: soft drop
- space: hard drop
- `p`: pause
- `r`: restart after game over
- `q`: quit

## Notes

- The firmware does not use an operating system.
- The game renders in the serial terminal.
- Score increases for cleared lines, soft drops, and hard drops.
- The game shows a preview of the next piece.
- The best score is stored in `highscore.dat` in the directory where QEMU is started. It survives game restarts and new firmware loads.
- On real hardware, replace the semihosting file access with a flash or NVRAM driver.
