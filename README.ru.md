# Прошивка Тетрис (AArch64 ASM) для QEMU mach-virt

Бар-метал Тетрис на ассемблере AArch64. Запускается на машине QEMU `virt`, вывод и ввод идут через UART PL011.

## Сборка

Установите кросс-компилятор AArch64 (например `aarch64-none-elf-gcc`) и QEMU для AArch64.

```sh
make
```

Получатся файлы `build/tetris.elf` и `build/tetris.bin`.

Если у компилятора другой префикс:

```sh
make CROSS=aarch64-linux-gnu-
```

## Запуск

```sh
qemu-system-aarch64 -machine virt -cpu cortex-a57 -m 128 \
  -kernel build/tetris.elf -nographic
```

## Управление

- `a` / `d`: влево / вправо
- `w`: поворот
- `s`: мягкий сброс
- пробел: жёсткий сброс
- `p`: пауза
- `r`: перезапуск после проигрыша
- `q`: выход

## Примечания

- Прошивка работает без операционной системы.
- Игра рисуется в последовательном терминале.
- English version: [README.md](README.md).
