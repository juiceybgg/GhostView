// STAND-IN for the game's Data/Structs/LeaderboardRowStruct.as - compile-time only (merge.py drops it, binds by name).
// One row of the game's leaderboard: Time is exact (the ghost files only keep 0.05 s steps).
struct FLeaderboardRowStruct
{
    int Rank;
    FString Name;
    FTimespan Time;
    FString SpeedrunId;
    UTexture2D Avatar;
    int64 SteamID;
    int64 UGCHandle;
    FString LevelName;
    bool IsRobertaMode;
    bool IsAllObjects;
    bool bHasRunStats;
    int DistanceUnits;
    int HorizontalDistanceUnits;
    int AvgSpeedUnits;
    int AvgHorizontalSpeedUnits;
    int StartSpeedUnits;
    bool bIdentityMasked;
    int SubmittedUnixTime;
}
