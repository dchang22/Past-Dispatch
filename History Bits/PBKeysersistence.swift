import Foundation

enum HBKeys {
    static let recentIDs = "hb_recent_ids"               // Set<UUID>
    static let todayDateKey = "hb_today_date_key"        // "yyyy-MM-dd"
    static let todayIDs = "hb_today_ids"                 // [UUID]
    static let dailyReadCount = "hb_daily_read_count"    // Int
    static let savedIDs = "hb_saved_ids"                 // Set<UUID>
    static let unlockedTodayIDs = "hb_unlocked_today_ids"// Set<UUID> opened today
}
