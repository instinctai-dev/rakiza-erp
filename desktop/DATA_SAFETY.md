# Data protection plan (Rakiza ERP desktop)

Where data lives
- Database: `%APPDATA%\dev.rakiza\Rakiza ERP\data\rakiza.db` (SQLite). Shown in Settings.
- Backups: `Documents\RakizaERP\backups\`. This is outside the program folder, so uninstalling or updating does not remove them.

What protects the data
1. Safe writes. Every create, edit and delete runs in one SQLite transaction (WAL mode, `synchronous=FULL`). A crash or power cut leaves either the old or the new state, never half a record.
2. Automatic backups. One at program start, and one 2 minutes after changes. The newest 20 automatic backups are kept. Each backup is a consistent snapshot (`VACUUM INTO`) and is opened and checked before it counts.
3. Safety backups. Before every restore, import, clear and demo load a backup is made. These are kept separately (newest 30).
4. Self-repair. If the database fails its integrity check at start, the broken file is moved to the backup folder (`corrupt-*.db`), the newest healthy backup is restored, and the user is told.
5. Export. Settings has JSON export (all data, re-importable) and CSV export (one file per table, Excel-friendly, formula-safe). Exports are written through a temp file and renamed.
6. Reset. "Clear data and start using" empties the system after a backup. "Load demo data" puts sample data back.

What it does not cover
- Disk failure or a lost PC: copy the backup folder or a JSON export to a USB drive or cloud storage regularly.
- There is no multi-user access control. One PC, one database. Use Windows account security and disk encryption (BitLocker) for confidentiality.

Verified automatically
Every CI build runs `RakizaERP.exe --selftest`: create, backup, delete, restore, JSON export, clear, import, reject a foreign file, damage the database file and check it recovers from backup.
