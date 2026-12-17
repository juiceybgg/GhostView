// STAND-IN for the game's own UI/InputViewer.as - compile-time only (dropped by merge.py; the real
// class and functions are used at runtime, matched by name + signature).
// Used to clone the native input viewer and drive the copy from a ghost's input mask.
UCLASS()
class UInputViewer : UUserWidget
{
    UPROPERTY()
    bool bMoveForward;
    UPROPERTY()
    bool bMoveBackward;
    UPROPERTY()
    bool bMoveRight;
    UPROPERTY()
    bool bMoveLeft;
    UPROPERTY()
    bool bTurn;
    UPROPERTY()
    bool bLookUp;
    UPROPERTY()
    bool bCrouch;
    UPROPERTY()
    bool bInteract;
    UPROPERTY()
    bool bRaiseHands;
    UPROPERTY()
    bool bJump;
    UPROPERTY()
    bool bPause;
    UPROPERTY()
    bool bReset;
    UPROPERTY()
    bool bRestartLevel;
    UPROPERTY()
    ANewParkourCharacter ObservedCharacter;

    UFUNCTION()
    void SetObservedCharacter(ANewParkourCharacter C)
    {
    }
}
