# vanta-spawn

Spawn location selector for [Vanta Core](https://github.com/Vanta-Core-FiveM/vanta-core). Forked from qb-spawn.

Players choose where to spawn after selecting a character: their last location, a public spawn point from
`config.lua`, a house they own, or (for new characters) a starting apartment.

## Requirements

- [vanta-core](https://github.com/Vanta-Core-FiveM/vanta-core)
- [oxmysql](https://github.com/overextended/oxmysql)
- [vanta-multicharacter](https://github.com/Vanta-Core-FiveM/vanta-multicharacter), which opens the selector

### Optional

- qb-apartments: starting apartments for new characters. It sends its apartment list to the selector,
  so this resource no longer needs `@qb-apartments/config.lua` and starts without it.
- qb-houses: spawning at owned houses

## Installation

Put this folder in your `resources` directory and add, after `vanta-core`:

```cfg
ensure vanta-spawn
```

Spawn points are in `Config.Spawns` in `config.lua`. The resource also answers to the `qb-spawn` name and the
`qb-spawn:client:*` events that qb-apartments triggers.

## Credits

Based on qb-spawn by the QBCore Framework team and contributors; their history is kept in this repository's git log.

## License

    vanta-spawn
    Copyright (C) 2026 Vanta Core contributors

    Based on qb-spawn, QBCore Framework
    Copyright (C) 2021 Joshua Eger

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>
