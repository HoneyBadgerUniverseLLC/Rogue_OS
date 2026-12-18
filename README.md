# Rogue/OS

[Start here: User guide](docs/USER_GUIDE.md) | [Technical guide](docs/TECHNICAL_GUIDE.md)

An early-stage 65C02 operating system project for the PICO-56 and its HBC-56 architecture. Planned work includes a native kernel, shell, video, input, sound and applications.

A host-tested interactive ROM prototype is available in this branch. The I1 interactive shell passed owner hardware tests; I2 system commands and scrolling passed owner hardware checks. I3 passed owner physical checks for storage, native app loading and TesseraGrid. I4 passed host tests and owner physical qualification, including SD removal/reinsertion, three consecutive cold boots and normal reset. See [storage and applications](docs/STORAGE_APPS.md). See [interactive ROM](docs/INTERACTIVE_ROM.md) and [I2 system commands](docs/SYSTEM_COMMANDS.md).

[Roadmap](docs/ROADMAP.md) | [PICO-56 upstream](https://github.com/visrealm/pico-56)

## License

Original Rogue/OS project code is licensed under [GPLv3](LICENSE), except independently authored [TesseraGrid source](apps/LICENSE-MIT) (MIT). Any later incorporated upstream components retain their applicable licenses and attribution notices.
