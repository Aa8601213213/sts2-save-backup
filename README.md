# Slay the Spire 2 Save Backup / 杀戮尖塔2 存档防丢工具

Unofficial, plain-text Windows batch tool to snapshot and restore your **Slay the Spire 2** (Steam, AppID 2868840) saves before updating, switching beta branches or installing mods. No network access, no registry writes, never deletes your original save. Bilingual (EN/中文) menu.

## Usage
1. Download `sts2_save_backup.bat` (or clone the repo) and **close the game**.
2. Double-click it:
   - `1` Backup now - timestamped snapshot in `backups/` next to the script
   - `2` List snapshots and restore (auto-backs up the current state first)
   - `3` Choose the save folder manually (drag a folder into the window)
3. CLI: `sts2_save_backup.bat backup ["dir"]` | `list` | `restore <N> ["dir"]`
4. Env vars: `STS2_SRC=<save dir>`, `STS2_BACKUP=<backup root>`

Auto-detected locations:
- `%APPDATA%\SlayTheSpire2\steam\<SteamID>`
- `Steam\userdata\<SteamID>\2868840\remote` (Steam Cloud copy)

## Why
Steam Cloud sync is "newest wins": a corrupted save (crash, power loss, mod error, branch switch) can overwrite a good cloud copy. A manual snapshot first is the safest path.

## Also included
`update_cheatsheet_zh.html` - offline Chinese cheat sheet of official update notes (v0.115.0 beta), each entry cites its Steam announcement.

## 中文简介
非官方、明文可读的批处理工具，更新游戏/切 beta 分支/装 MOD 前一键备份与回滚存档。只用系统自带 robocopy/powershell，不联网、不删原档。先退出游戏，双击 `sts2_save_backup.bat`，按 1 备份、2 回滚、3 手动指定目录。

## Disclaimer
Not affiliated with Mega Crit. Contains no game files. Use at your own risk; close the game first. MIT License.
