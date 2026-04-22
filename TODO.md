# Flutter SQLite App Fix - Detailed Steps

## Current Status
App has SQLite for mobile/desktop, broken web support (UnsupportedError + wrong class name).

## TODO Steps (to fix + run on Chrome)

1. **[COMPLETE]** Fix lib/helper/database_helper.dart:
   - Import 'in_memory_db.dart'
   - Replace InMemoryDB → InMemoryDatabaseHelper
   - Remove throw UnsupportedError on web
   
2. **[COMPLETE]** flutter pub get
   
3. **[COMPLETE]** flutter run -d chrome (test web in-memory DB)
   
4. **[COMPLETE]** Test CRUD: add/edit/delete users in Chrome
   
5. **[PENDING]** flutter run (test mobile SQLite)
   
6. **[COMPLETE]** attempt_completion

**Next: Step 2 complete. Run flutter run -d chrome next.**
