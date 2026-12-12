// STAND-IN for the game's Data/LeaderboardRowData.as - compile-time only (merge.py drops it, binds by name).
UCLASS()
class ULeaderboardRowData : UObject
{
    UPROPERTY()
    FLeaderboardRowStruct LeaderboardRowData;
}
