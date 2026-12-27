# Windows memory check

One small file that shows what is really using the memory on a Windows PC or server, including things Task Manager makes hard to spot.

## How to use it

Press **Code > Download ZIP** above and extract it. Double-click `memory_check.bat` and allow it. It writes `memory_check.txt` next to itself, with the programs, virtual machines and drivers using memory, and the names of what starts with Windows. It only reads and changes nothing.

## What it lists

- Free and total memory, and how much programs have asked for
- Memory per program, with every copy added together, so 600 small Chromes show up as one big number
- The biggest single processes and what started them
- Hyper-V virtual machines, driver memory and the page file
- What starts with Windows, by name

## Before you share the results

Look through the file before you post it anywhere, because it names the programs on your PC.

## Problems or ideas

Open an [issue](../../issues) and say what you did and what happened. Please take out anything private first.

## License

[MIT](LICENSE): free to use, change and share. It comes with no warranty.

Made with [Claude](https://claude.ai).
