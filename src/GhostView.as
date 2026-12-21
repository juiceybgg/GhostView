// GhostView - keep leaderboard ghosts and watch one or two of them side by side.
//
// Keep: load a ghost from the leaderboard (the eye) and a small "keep ghost" button shows under the ghost
//       panel. Click it and a copy is saved to Saved/GhostView/<map>/ (the game deletes its downloaded
//       ghosts on the next start).
// F5 (in a level): the list of ghosts for this map. Click one or two (click again to unselect), then Watch.
//       Two ghosts play side by side on the same clock; the faster one waits at its finish. When both are
//       done you are put back at the start of the level and the list opens again with the same picks.
// Settings (button in the list): picture fit / fill, field of view, side by side or one, sides, labels,
//       and whether to go back to the start after watching.
// Read only: never changes times, leaderboards or the game's own ghost files.

// Tier numbers of the shared ghost index rows (same values as MU_GHOST_TIER_* in the kit: a constant declared in another file is not visible here).
const int GV_TIER_KEPT = 0;
const int GV_TIER_LOCAL = 1;
const int GV_TIER_DOWNLOADED = 2;
const float32 GV_W = 760;
const float32 GV_H = 600;
const int GV_ROWS = 14;
const float32 GV_ROW_Y = 92;
const float32 GV_ROW_H = 28;
const float32 GV_KEEP_W = 170;
const float32 GV_KEEP_X = 0.0755;   // leaderboard: under RESTART / SHARE / IMPORT, clear of the game's ghost panel
const float32 GV_KEEP_Y = 0.885;
const int GV_OPTS = 10;
const int GV_THEME_LINE = 8;
const int GV_THEMES = 10;
const float64 GV_SPEED_SCALE = 1.0;
const FString GV_VERSION = "1.6.1";

// Picture defaults (steps), chosen to look close to the game's own view. 0 is the plain capture.
int GvLookDef(int S)
{
    if (S == 0) return -3;      // brightness: -0.75 stop
    if (S == 1) return 1;       // gamma: 1.05
    if (S == 2) return -4;      // contrast: 0.80
    return 0;
}

// Themes: colour of the windows and text. Ghost 1 / ghost 2 / accent / text / dim text / panel.
FString GvThemeName(int T)
{
    if (T == 1) return "Matrix";
    if (T == 2) return "Lo-fi Dusk";
    if (T == 3) return "Ocean Calm";
    if (T == 4) return "Sakura";
    if (T == 5) return "Vaporwave";
    if (T == 6) return "Forest";
    if (T == 7) return "Ember";
    if (T == 8) return "Mono";
    if (T == 9) return "Midnight Jazz";
    return "Default";
}

int GvTheme()
{
    UGvSubsystem S = UGvSubsystem::Get();
    if (S == nullptr || S.Opt == nullptr)
        return 0;
    return Math::Clamp(S.Opt.Theme, 0, GV_THEMES - 1);
}

// Role: 0 ghost 1, 1 ghost 2, 2 text, 3 dim text, 4 accent, 5 panel.
FLinearColor GvCol(int Role)
{
    int T = GvTheme();
    if (T == 1)
    {
        if (Role == 0) return FLinearColor(0.3, 1.0, 0.4, 1);
        if (Role == 1) return FLinearColor(0.8, 1.0, 0.8, 1);
        if (Role == 2) return FLinearColor(0.62, 1.0, 0.62, 1);
        if (Role == 3) return FLinearColor(0.2, 0.55, 0.25, 1);
        if (Role == 4) return FLinearColor(0.3, 1.0, 0.4, 1);
        return FLinearColor(0.0, 0.03, 0.0, 0.96);
    }
    if (T == 2)
    {
        if (Role == 0) return FLinearColor(0.65, 0.7, 1.0, 1);
        if (Role == 1) return FLinearColor(1.0, 0.66, 0.6, 1);
        if (Role == 2) return FLinearColor(0.95, 0.88, 0.92, 1);
        if (Role == 3) return FLinearColor(0.6, 0.52, 0.65, 1);
        if (Role == 4) return FLinearColor(0.95, 0.6, 0.75, 1);
        return FLinearColor(0.07, 0.05, 0.1, 0.95);
    }
    if (T == 3)
    {
        if (Role == 0) return FLinearColor(0.4, 0.85, 0.95, 1);
        if (Role == 1) return FLinearColor(0.95, 0.85, 0.55, 1);
        if (Role == 2) return FLinearColor(0.85, 0.95, 0.98, 1);
        if (Role == 3) return FLinearColor(0.45, 0.6, 0.68, 1);
        if (Role == 4) return FLinearColor(0.4, 0.95, 0.85, 1);
        return FLinearColor(0.02, 0.06, 0.09, 0.95);
    }
    if (T == 4)
    {
        if (Role == 0) return FLinearColor(1.0, 0.7, 0.82, 1);
        if (Role == 1) return FLinearColor(0.75, 0.9, 0.75, 1);
        if (Role == 2) return FLinearColor(1.0, 0.92, 0.95, 1);
        if (Role == 3) return FLinearColor(0.7, 0.55, 0.62, 1);
        if (Role == 4) return FLinearColor(1.0, 0.6, 0.75, 1);
        return FLinearColor(0.09, 0.05, 0.07, 0.95);
    }
    if (T == 5)
    {
        if (Role == 0) return FLinearColor(0.4, 0.95, 1.0, 1);
        if (Role == 1) return FLinearColor(1.0, 0.45, 0.85, 1);
        if (Role == 2) return FLinearColor(0.95, 0.9, 1.0, 1);
        if (Role == 3) return FLinearColor(0.6, 0.5, 0.75, 1);
        if (Role == 4) return FLinearColor(1.0, 0.45, 0.85, 1);
        return FLinearColor(0.06, 0.03, 0.1, 0.95);
    }
    if (T == 6)
    {
        if (Role == 0) return FLinearColor(0.55, 0.85, 0.55, 1);
        if (Role == 1) return FLinearColor(0.95, 0.8, 0.5, 1);
        if (Role == 2) return FLinearColor(0.9, 0.95, 0.88, 1);
        if (Role == 3) return FLinearColor(0.5, 0.6, 0.5, 1);
        if (Role == 4) return FLinearColor(0.6, 0.9, 0.5, 1);
        return FLinearColor(0.03, 0.06, 0.04, 0.95);
    }
    if (T == 7)
    {
        if (Role == 0) return FLinearColor(1.0, 0.55, 0.25, 1);
        if (Role == 1) return FLinearColor(1.0, 0.85, 0.4, 1);
        if (Role == 2) return FLinearColor(1.0, 0.92, 0.85, 1);
        if (Role == 3) return FLinearColor(0.7, 0.55, 0.45, 1);
        if (Role == 4) return FLinearColor(1.0, 0.5, 0.2, 1);
        return FLinearColor(0.08, 0.03, 0.02, 0.95);
    }
    if (T == 8)
    {
        if (Role == 0) return FLinearColor(1.0, 1.0, 1.0, 1);
        if (Role == 1) return FLinearColor(0.62, 0.62, 0.62, 1);
        if (Role == 2) return FLinearColor(0.95, 0.95, 0.95, 1);
        if (Role == 3) return FLinearColor(0.5, 0.5, 0.5, 1);
        if (Role == 4) return FLinearColor(1.0, 1.0, 1.0, 1);
        return FLinearColor(0.02, 0.02, 0.02, 0.96);
    }
    if (T == 9)
    {
        if (Role == 0) return FLinearColor(0.55, 0.65, 1.0, 1);
        if (Role == 1) return FLinearColor(0.95, 0.75, 0.4, 1);
        if (Role == 2) return FLinearColor(0.92, 0.9, 0.85, 1);
        if (Role == 3) return FLinearColor(0.55, 0.55, 0.62, 1);
        if (Role == 4) return FLinearColor(0.95, 0.75, 0.4, 1);
        return FLinearColor(0.03, 0.04, 0.08, 0.95);
    }
    if (Role == 0) return FLinearColor(0.56, 0.85, 1.0, 1);
    if (Role == 1) return FLinearColor(1.0, 0.72, 0.15, 1);
    if (Role == 2) return FLinearColor(0.92, 0.93, 0.95, 1);
    if (Role == 3) return FLinearColor(0.55, 0.57, 0.62, 1);
    if (Role == 4) return FLinearColor(0.45, 0.95, 0.55, 1);
    return FLinearColor(0.03, 0.035, 0.045, 0.95);
}

FLinearColor GvBlue() { return GvCol(0); }
FLinearColor GvGold() { return GvCol(1); }
FLinearColor GvWhite() { return GvCol(2); }
FLinearColor GvGrey() { return GvCol(3); }
FLinearColor GvGreen() { return GvCol(4); }

// Settings, saved between sessions.
UCLASS()
class UGvSave : USaveGame
{
    UPROPERTY()
    bool bFill = false;         // false: whole view with bars (looks like the game), true: crop to fill the half
    UPROPERTY()
    int Fov = 100;
    UPROPERTY()
    bool bOnlyFirst = false;    // two picked: show only the first one
    UPROPERTY()
    bool bSwap = false;         // second ghost on the left
    UPROPERTY()
    bool bCinematic = false;    // nothing on screen but the picture (the timeline shows when paused / on a playback key)
    UPROPERTY()
    TArray<FString> MapTitles;      // workshop maps: the map's title ...
    UPROPERTY()
    TArray<FString> MapIds;         // ... and the ws_<id> its ghosts carry (learned when the game shows it)
    UPROPERTY()
    bool bNoLabels = false;
    UPROPERTY()
    bool bAlphaFix = false;     // set automatically when the watch picture comes out transparent/black (capture alpha 0): composite onto an opaque target
    UPROPERTY()
    bool bFeel = false;         // watch camera movement (lean, wider view at speed, landing dip, slide eye, rumble); off by default
    UPROPERTY()
    bool bStay = false;         // after watching: stay where you are instead of going back to the start
    UPROPERTY()
    bool bShowCp = false;       // compare: also show the split at the last checkpoint
    UPROPERTY()
    int Theme = 0;
    UPROPERTY()
    int PickX = 0;                  // where you moved the list and the settings window (offset from the middle)
    UPROPERTY()
    int PickY = 0;
    UPROPERTY()
    int OptX = 0;
    UPROPERTY()
    int OptY = 0;
    UPROPERTY()
    int LookBright = -3;             // watch picture: brightness in quarter stops (0 = as before)
    UPROPERTY()
    int LookGamma = 1;              // gamma in 5 steps around 1.00
    UPROPERTY()
    int LookContrast = -4;           // contrast in 5 steps around 1.00
    UPROPERTY()
    int LookColour = 0;             // colour (saturation) in 5 steps around 1.00
    UPROPERTY()
    TArray<FString> NoteKeys;       // ghost key ...
    UPROPERTY()
    TArray<FString> NoteTexts;      // ... and your short note for it
    UPROPERTY()
    TArray<FString> SeenKeys;       // ghost keys in the order GhostView first listed them (for newest / oldest)
    UPROPERTY()
    int SortBy = 2;                 // 0 name, 1 time, 2 date (first seen)
    UPROPERTY()
    bool bSortFlip = false;         // false: A-Z / fastest / newest first
}

// One ghost we can watch.
struct FGvGhost
{
    FString Path;
    FString Who;
    float64 Time = 0;
    int Kind = 0;       // 0 kept, 1 yours, 2 leaderboard (not kept yet)
    FString Key;
    int Age = 0;        // place in the first-seen order (higher = newer)
}

// One picture's camera-feel state (smoothed, one per side of the watch).
struct FGvCine
{
    float64 Last = 0;
    float64 Roll = 0;
    float64 Fov = 100;
    float64 Eye = 0;
    float64 LandAt = -10;
    float64 LandAmt = 0;
    int Ix = 0;
    bool bAir = false;
    bool bSlide = false;
};

// A camera that follows one recording.
UCLASS()
class AGvCam : AActor
{
    UPROPERTY(DefaultComponent, RootComponent)
    USceneCaptureComponent2D Cap;
}

// Small helpers shared by the widgets.
UCLASS()
class UGvWidget : UUserWidget
{
    UCanvasPanel Root;
    UTextBlock MoveTx;          // "Move" / "Save" button text
    UCanvasPanel CancelCv;      // the Cancel button, only while moving
    UTextBlock MoveHint;        // top right, only while moving

    // Move / Save and Cancel buttons for a window.
    void AddMoveButtons(UCanvasPanel P, UObject Owner, FName FnMove, FName FnCancel, float X, float Y, float W)
    {
        Rect(P, FLinearColor(1, 1, 1, 0.08), X, Y, 80, 28);
        MoveTx = Text(P, "Move", 12, GvWhite(), X + 14, Y + 6);
        Hit(P, Owner, FnMove, X, Y, 80, 28);
        CancelCv = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        UCanvasPanelSlot CS = P.AddChildToCanvas(CancelCv);
        CS.SetPosition(FVector2D(X + 88, Y));
        CS.SetSize(FVector2D(80, 28));
        Rect(CancelCv, FLinearColor(1, 1, 1, 0.08), 0, 0, 80, 28);
        Text(CancelCv, "Cancel", 12, GvWhite(), 12, 6);
        Hit(CancelCv, Owner, FnCancel, 0, 0, 80, 28);
        CancelCv.SetVisibility(ESlateVisibility::Collapsed);
        MoveHint = Text(P, "Use the arrow keys to move this window", 11, GvGreen(), W - 262, 3);
        MoveHint.SetVisibility(ESlateVisibility::Collapsed);
    }

    UCanvasPanel MakeRoot()
    {
        Root = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        SetRootWidget(Root);
        return Root;
    }

    // A panel of the given size in the middle of the screen.
    UCanvasPanel Centered(float W, float H)
    {
        UCanvasPanel P = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        UCanvasPanelSlot PS = Root.AddChildToCanvas(P);
        FAnchors Mid;
        Mid.Minimum = FVector2D(0.5, 0.5);
        Mid.Maximum = FVector2D(0.5, 0.5);
        PS.SetAnchors(Mid);
        PS.SetAlignment(FVector2D(0.5, 0.5));
        PS.SetPosition(FVector2D(0, 0));
        PS.SetSize(FVector2D(W, H));
        Rect(P, GvCol(5), 0, 0, W, H);
        Rect(P, GvCol(4), 0, 0, W, 3);
        return P;
    }

    UImage Rect(UCanvasPanel Into, FLinearColor C, float X, float Y, float W, float H)
    {
        UImage I = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        I.SetColorAndOpacity(C);
        UCanvasPanelSlot S = Into.AddChildToCanvas(I);
        S.SetPosition(FVector2D(X, Y));
        S.SetSize(FVector2D(W, H));
        return I;
    }

    UTextBlock Text(UCanvasPanel Into, FString V, int Size, FLinearColor C, float X, float Y)
    {
        UTextBlock T = Cast<UTextBlock>(ConstructWidget(TSubclassOf<UWidget>(UTextBlock::StaticClass())));
        FSlateFontInfo F = T.Font;
        F.Size = Size;
        T.SetFont(F);
        T.SetShadowOffset(FVector2D(1, 1));
        T.SetShadowColorAndOpacity(FLinearColor(0, 0, 0, 0.8));
        T.SetText(FText::FromString(V));
        T.SetColorAndOpacity(FSlateColor(C));
        UCanvasPanelSlot S = Into.AddChildToCanvas(T);
        S.SetPosition(FVector2D(X, Y));
        S.SetAutoSize(true);
        return T;
    }

    UButton Hit(UCanvasPanel Into, UObject Owner, FName Fn, float X, float Y, float W, float H)
    {
        UButton B = Cast<UButton>(ConstructWidget(TSubclassOf<UWidget>(UButton::StaticClass())));
        B.SetBackgroundColor(FLinearColor(0, 0, 0, 0));
        B.SetColorAndOpacity(FLinearColor(1, 1, 1, 0));
        UCanvasPanelSlot S = Into.AddChildToCanvas(B);
        S.SetPosition(FVector2D(X, Y));
        S.SetSize(FVector2D(W, H));
        B.OnClicked.AddUFunction(Owner, Fn);
        B.IsFocusable = false;      // never take keyboard focus: Esc / Tab must still reach the game
        return B;
    }

    // An invisible button over the whole window, under everything else: press on empty background and drag to move it.
    UButton DragHit(UCanvasPanel Into, UObject Owner, FName Fn, float W, float H)
    {
        UButton B = Cast<UButton>(ConstructWidget(TSubclassOf<UWidget>(UButton::StaticClass())));
        B.SetBackgroundColor(FLinearColor(0, 0, 0, 0));
        B.SetColorAndOpacity(FLinearColor(1, 1, 1, 0));
        UCanvasPanelSlot S = Into.AddChildToCanvas(B);
        S.SetPosition(FVector2D(0, 0));
        S.SetSize(FVector2D(W, H));
        B.OnPressed.AddUFunction(Owner, Fn);
        B.OnReleased.AddUFunction(Owner, n"OnDragEnd");
        B.IsFocusable = false;
        return B;
    }

    void Set(UTextBlock T, FString V, FLinearColor C)
    {
        T.SetText(FText::FromString(V));
        T.SetColorAndOpacity(FSlateColor(C));
    }
}

// The faint "keep ghost" button under the leaderboard's ghost panel.
UCLASS()
class UGvKeep : UGvWidget
{
    UImage Bg;
    UTextBlock Label;
    UButton Btn;

    void Build(UObject Owner)
    {
        MakeRoot();
        UCanvasPanel Box = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        UCanvasPanelSlot S = Root.AddChildToCanvas(Box);
        FAnchors A;
        A.Minimum = FVector2D(GV_KEEP_X, GV_KEEP_Y);
        A.Maximum = FVector2D(GV_KEEP_X, GV_KEEP_Y);
        S.SetAnchors(A);
        S.SetPosition(FVector2D(0, 0));
        S.SetSize(FVector2D(GV_KEEP_W, 30));
        Bg = Rect(Box, FLinearColor(1, 1, 1, 0.07), 0, 0, GV_KEEP_W, 30);
        Label = Text(Box, "keep ghost", 11, FLinearColor(1, 1, 1, 0.4), 10, 7);
        Btn = Hit(Box, Owner, n"OnKeep", 0, 0, GV_KEEP_W, 30);
        SetVisibility(ESlateVisibility::SelfHitTestInvisible);
    }
}

// The F5 window: list of ghosts, pick two, watch.
UCLASS()
class UGvPicker : UGvWidget
{
    UCanvasPanel Panel;
    UTextBlock Sub;
    UTextBlock Foot;
    TArray<UTextBlock> Rows;
    TArray<UButton> RowHit;
    TArray<UImage> RowBg;
    TArray<UTextBlock> Btns;
    TArray<UTextBlock> DelTx;
    TArray<UButton> DelHit;
    TArray<UImage> DelBg;
    UCanvasPanel NoteCv;
    UImage NoteBg;
    UTextBlock NoteTx;
    TArray<UTextBlock> Sorts;

    // While the list pauses the game the subsystem's timer stops; widget Tick keeps running, so it drives Poll then.
    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry MyGeometry, float InDeltaTime)
    {
        UGvSubsystem S = UGvSubsystem::Get();
        if (S != nullptr && ((S.bWePaused && Gameplay::IsGamePaused()) || S.bHanded || S.bMenuWas))
            S.Poll();
    }

    void Build(UObject Owner)
    {
        MakeRoot();
        Panel = Centered(GV_W, GV_H);
        DragHit(Panel, Owner, n"OnDragPicker", GV_W, GV_H);
        AddMoveButtons(Panel, Owner, n"OnMovePicker", n"OnMoveCancelP", 150, 18, GV_W);
        Text(Panel, "GHOSTS", 22, GvWhite(), 24, 16);
        for (int b = 0; b < 3; b++)
        {
            float X = GV_W - 16 - (3 - b) * 132;
            Rect(Panel, FLinearColor(1, 1, 1, 0.06), X, 18, 124, 28);
            Sorts.Add(Text(Panel, "", 12, GvGrey(), X + 10, 24));
            Hit(Panel, Owner, FName(f"OnSort{b}"), X, 18, 124, 28);
        }
        Sub = Text(Panel, "", 11, GvGrey(), 26, 54);
        for (int i = 0; i < GV_ROWS; i++)
        {
            RowBg.Add(Rect(Panel, FLinearColor(1, 1, 1, 0), 16, GV_ROW_Y + i * GV_ROW_H - 3, GV_W - 32, GV_ROW_H - 2));
            Rows.Add(Text(Panel, "", 14, GvWhite(), 28, GV_ROW_Y + i * GV_ROW_H));
            RowHit.Add(Hit(Panel, Owner, FName(f"OnRow{i}"), 16, GV_ROW_Y + i * GV_ROW_H - 3, GV_W - 32, GV_ROW_H - 2));
            // Small delete button at the right end of a kept row (shown only on kept rows).
            DelBg.Add(Rect(Panel, FLinearColor(1, 1, 1, 0.08), GV_W - 16 - 48, GV_ROW_Y + i * GV_ROW_H - 3, 48, GV_ROW_H - 2));
            DelTx.Add(Text(Panel, "x", 12, GvGrey(), GV_W - 16 - 40, GV_ROW_Y + i * GV_ROW_H));
            DelHit.Add(Hit(Panel, Owner, FName(f"OnDel{i}"), GV_W - 16 - 48, GV_ROW_Y + i * GV_ROW_H - 3, 48, GV_ROW_H - 2));
        }
        for (int b = 0; b < 5; b++)
        {
            Rect(Panel, FLinearColor(1, 1, 1, 0.08), 20 + b * 146, 500, 138, 40);
            Btns.Add(Text(Panel, "", 13, GvWhite(), 32 + b * 146, 510));
            Hit(Panel, Owner, FName(f"OnBtn{b}"), 20 + b * 146, 500, 138, 40);
        }
        Foot = Text(Panel, "", 11, GvGrey(), 26, 558);
        // Note for the one picked ghost (shown only while exactly one is picked): click it, type, Enter.
        NoteCv = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        UCanvasPanelSlot NS = Panel.AddChildToCanvas(NoteCv);
        NS.SetSize(FVector2D(260, 24));
        NoteBg = Rect(NoteCv, FLinearColor(1, 1, 1, 0.08), 0, 0, 260, 24);
        NoteTx = Text(NoteCv, "", 12, GvWhite(), 8, 4);
        Hit(NoteCv, Owner, n"OnNoteClick", 0, 0, 260, 24);
        NoteCv.SetVisibility(ESlateVisibility::Collapsed);
        SetVisibility(ESlateVisibility::SelfHitTestInvisible);
    }
}

// The settings window: one line per option, click to change.
UCLASS()
class UGvOptions : UGvWidget
{
    UCanvasPanel Drop;
    TArray<UImage> DropBg;
    TArray<UTextBlock> DropTx;
    TArray<UButton> DropHit;
    TArray<UTextBlock> Lines;
    TArray<UButton> LineHit;
    TArray<UImage> LineBg;
    TArray<UTextBlock> SlLabel;
    TArray<UTextBlock> SlValue;
    TArray<UImage> SlMark;
    UCanvasPanel Panel;

    void Build(UObject Owner)
    {
        MakeRoot();
        UCanvasPanel P = Centered(560, 676);
        Panel = P;
        DragHit(P, Owner, n"OnDragOpts", 560, 676);
        AddMoveButtons(P, Owner, n"OnMoveOpts", n"OnMoveCancelO", 200, 16, 560);
        Text(P, "SETTINGS", 20, GvWhite(), 24, 16);
        Text(P, "Click a line to change it.", 11, GvGrey(), 26, 50);
        for (int i = 0; i < GV_OPTS; i++)
        {
            LineBg.Add(Rect(P, FLinearColor(1, 1, 1, 0), 16, 84 + i * 34 - 4, 528, 30));
            Lines.Add(Text(P, "", 14, GvWhite(), 28, 84 + i * 34));
            LineHit.Add(Hit(P, Owner, FName(f"OnOpt{i}"), 16, 84 + i * 34 - 4, 528, 30));
        }
        // Picture sliders: click - or + (or the bar's ends). They change the watch view live.
        float SlY = 84 + GV_OPTS * 34 + 14;
        Rect(P, FLinearColor(1, 1, 1, 0.12), 20, SlY - 8, 520, 1);
        Text(P, "WATCH PICTURE   click - or + (live, saved). The white tick is the default.", 12, GvGrey(), 28, SlY - 2);
        for (int s = 0; s < 4; s++)
        {
            float Y = SlY + 26 + s * 34;
            SlLabel.Add(Text(P, "", 14, GvWhite(), 28, Y));
            Rect(P, FLinearColor(1, 1, 1, 0.08), 252, Y - 3, 30, 26);
            Text(P, "-", 16, GvWhite(), 262, Y - 2);
            Hit(P, Owner, FName(f"OnSlDn{s}"), 252, Y - 3, 30, 26);
            Rect(P, FLinearColor(1, 1, 1, 0.18), 290, Y + 8, 160, 4);
            SlMark.Add(Rect(P, GvGreen(), 290, Y + 2, 6, 16));
            float TickF = (GvLookDef(s) - (s == 0 ? -8 : -10)) * 1.0 / (s == 0 ? 12 : 20);
            Rect(P, FLinearColor(1, 1, 1, 0.5), 290 + TickF * 154 + 2, Y + 4, 2, 12);
            Rect(P, FLinearColor(1, 1, 1, 0.08), 458, Y - 3, 30, 26);
            Text(P, "+", 16, GvWhite(), 466, Y - 2);
            Hit(P, Owner, FName(f"OnSlUp{s}"), 458, Y - 3, 30, 26);
            SlValue.Add(Text(P, "", 13, GvWhite(), 496, Y));
        }
        float CloseY = SlY + 26 + 4 * 34 + 14;
        Rect(P, FLinearColor(1, 1, 1, 0.08), 20, CloseY, 160, 40);
        Text(P, "Close", 13, GvWhite(), 36, CloseY + 10);
        Hit(P, Owner, n"OnOptClose", 20, CloseY, 160, 40);
        Rect(P, FLinearColor(1, 1, 1, 0.08), 200, CloseY, 200, 40);
        Text(P, "Reset picture", 13, GvWhite(), 216, CloseY + 10);
        Hit(P, Owner, n"OnLookReset", 200, CloseY, 200, 40);
        // Theme dropdown, opened from the theme line, to the right of the window.
        Drop = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        UCanvasPanelSlot DS = P.AddChildToCanvas(Drop);
        DS.SetPosition(FVector2D(566, 84 + GV_THEME_LINE * 34 - 4 - 150));
        DS.SetSize(FVector2D(220, GV_THEMES * 28 + 12));
        Rect(Drop, GvCol(5), 0, 0, 220, GV_THEMES * 28 + 12);
        Rect(Drop, GvCol(4), 0, 0, 220, 3);
        for (int t = 0; t < GV_THEMES; t++)
        {
            DropBg.Add(Rect(Drop, FLinearColor(1, 1, 1, 0), 6, 8 + t * 28, 208, 26));
            DropTx.Add(Text(Drop, GvThemeName(t), 13, GvWhite(), 16, 12 + t * 28));
            DropHit.Add(Hit(Drop, Owner, FName(f"OnTheme{t}"), 6, 8 + t * 28, 208, 26));
        }
        Drop.SetVisibility(ESlateVisibility::Collapsed);
        SetVisibility(ESlateVisibility::SelfHitTestInvisible);
    }
}

// Full-screen picture: one view, or two side by side, each with a label on top.
UCLASS()
class UGvScreen : UGvWidget
{
    UImage PicL;
    UImage PicR;
    UTextBlock LabelL;
    UTextBlock LabelR;
    UTextBlock SpeedL;
    UTextBlock SpeedR;
    UTextBlock Help;
    TArray<UImage> BarFill;     // 0 left, 1 right
    TArray<UImage> BarBack;
    TArray<float> BarX0;
    TArray<float> BarX1;
    float BarY = 1;
    float PicBottom = 1;        // where the pictures end (fraction of screen height)

    // bTwo: two pictures side by side. bFill: each picture fills its half (cropped) instead of a 16:9 box.
    void Build(UTextureRenderTarget2D RL, UTextureRenderTarget2D RR, bool bTwo, bool bFill, bool bCine = false)
    {
        MakeRoot();
        UImage Back = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        Back.SetColorAndOpacity(FLinearColor(0, 0, 0, 1));
        float Y0 = (bTwo && !bFill) ? 0.25 : 0.0;
        float Y1 = bTwo ? ((!bFill) ? 0.75 : 0.8) : 1.0;     // one ghost: the whole screen
        PicBottom = Y1;
        Place(Root.AddChildToCanvas(Back), 0, 1, 0, 1);
        PicL = Pic(RL);
        Place(Root.AddChildToCanvas(PicL), 0, bTwo ? 0.5 : 1.0, Y0, Y1);
        if (bTwo)
        {
            PicR = Pic(RR);
            Place(Root.AddChildToCanvas(PicR), 0.5, 1, Y0, Y1);
            UImage Line = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
            Line.SetColorAndOpacity(FLinearColor(0, 0, 0, 1));
            UCanvasPanelSlot LS = Root.AddChildToCanvas(Line);
            Place(LS, 0.5, 0.5, Y0, Y1);
            LS.SetOffsets(FMargin(-3, 0, 6, 0));
        }
        BarY = bCine ? 0.96 : Y1;
        LabelL = Label(0, Y0);
        LabelR = Label(0.5, Y0);
        LabelR.SetVisibility(bTwo ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        SpeedL = Text(Root, "", 30, GvBlue(), 0, 0);
        SpeedR = Text(Root, "", 30, GvGold(), 0, 0);
        SpeedL.SetVisibility(ESlateVisibility::Collapsed);
        SpeedR.SetVisibility(ESlateVisibility::Collapsed);
        Help = Text(Root, "", 12, FLinearColor(1, 1, 1, 0.5), 0, 0);
        UCanvasPanelSlot HS = Cast<UCanvasPanelSlot>(Help.Slot);
        FAnchors B;
        B.Minimum = FVector2D(0.5, 1.0);
        B.Maximum = FVector2D(0.5, 1.0);
        HS.SetAnchors(B);
        HS.SetPosition(FVector2D(-55, -30));
        if (bCine)
        {
            // our own thin timeline, only shown while paused / after a playback key
            if (bTwo)
            {
                AddBar(0.08, 0.46);
                AddBar(0.54, 0.92);
            }
            else
                AddBar(0.08, 0.92);
            ShowBars(false);
        }
        SetVisibility(ESlateVisibility::HitTestInvisible);
    }

    // Add a cloned native input viewer to this screen, anchored at the bottom of one half (above the speed line).
    void AddInputViewer(UInputViewer V, bool bRight)
    {
        if (V == nullptr || Root == nullptr)
            return;
        UCanvasPanelSlot S = Root.AddChildToCanvas(V);
        if (S == nullptr)
            return;
        FAnchors A;
        A.Minimum = FVector2D(bRight ? 0.75 : 0.25, PicBottom);
        A.Maximum = A.Minimum;
        S.SetAnchors(A);
        S.SetAlignment(FVector2D(1.0, 1.0));
        S.SetPosition(FVector2D(280, 0));
        S.SetSize(FVector2D(700, 400));
        V.SetVisibility(ESlateVisibility::HitTestInvisible);
    }

    void ShowBars(bool bShow)
    {
        for (int i = 0; i < BarFill.Num(); i++)
        {
            BarBack[i].SetVisibility(bShow ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
            BarFill[i].SetVisibility(bShow ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        }
    }

    // Timeline along the bottom of a picture: dark track, light fill up to the current time.
    void AddBar(float X0, float X1)
    {
        UImage Bk = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        Bk.SetColorAndOpacity(FLinearColor(0, 0, 0, 0.55));
        UCanvasPanelSlot S = Root.AddChildToCanvas(Bk);
        FAnchors A;
        A.Minimum = FVector2D(X0, BarY);
        A.Maximum = FVector2D(X1, BarY);
        S.SetAnchors(A);
        S.SetOffsets(FMargin(20, -26, 20, 8));
        UImage F = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        F.SetColorAndOpacity(FLinearColor(1, 1, 1, 0.85));
        Root.AddChildToCanvas(F);
        BarBack.Add(Bk);
        BarFill.Add(F);
        BarX0.Add(X0);
        BarX1.Add(X1);
        SetBar(BarFill.Num() - 1, 0, GvWhite());
    }

    void SetBar(int i, float64 Pct, FLinearColor C)
    {
        if (i >= BarFill.Num())
            return;
        float P = Math::Clamp(float(Pct), 0.0, 1.0);
        UCanvasPanelSlot S = Cast<UCanvasPanelSlot>(BarFill[i].Slot);
        FAnchors A;
        A.Minimum = FVector2D(BarX0[i], BarY);
        A.Maximum = FVector2D(BarX0[i] + (BarX1[i] - BarX0[i]) * P, BarY);
        S.SetAnchors(A);
        S.SetOffsets(FMargin(20, -26, 40 * P - 20, 8));
        BarFill[i].SetColorAndOpacity(C);
    }

    UImage Pic(UTextureRenderTarget2D RT)
    {
        UImage P = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        P.SetBrushResourceObject(RT);
        return P;
    }

    void Place(UCanvasPanelSlot S, float X0, float X1, float Y0, float Y1)
    {
        FAnchors A;
        A.Minimum = FVector2D(X0, Y0);
        A.Maximum = FVector2D(X1, Y1);
        S.SetAnchors(A);
        S.SetOffsets(FMargin(0, 0, 0, 0));
    }

    UTextBlock Label(float X, float Y)
    {
        UTextBlock T = Text(Root, "", 20, GvWhite(), 0, 0);
        UCanvasPanelSlot S = Cast<UCanvasPanelSlot>(T.Slot);
        FAnchors A;
        A.Minimum = FVector2D(X, Y);
        A.Maximum = FVector2D(X, Y);
        S.SetAnchors(A);
        S.SetPosition(FVector2D(24, 20));
        return T;
    }
}

// A tiny widget above the cloned input viewers: its Tick runs after theirs, so it can set their
// state after the viewer's own tick has reset it.
UCLASS()
class UGvInputDriver : UGvWidget
{
    void Build()
    {
        MakeRoot();
        SetVisibility(ESlateVisibility::HitTestInvisible);
    }

    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry MyGeometry, float InDeltaTime)
    {
        UGvSubsystem S = UGvSubsystem::Get();
        if (S != nullptr)
            S.DriveInputs();
    }
}

UCLASS()
class UGvSubsystem : UScriptWorldSubsystem
{
    FString Map;
    FString MapRaw;     // workshop maps: ghosts name the level ws_<id>, while Map is the map's title
    UGvSave Opt;
    bool bOptDirty = false;     // note changed in memory, not saved yet
    float64 NoteDirtyAt = 0;

    // keep button
    UGvKeep Keep;
    FString KeepPath;
    TArray<FString> KeptKeys;
    float64 NextKeepScan = 0;
    bool bMouseWas = false;

    // list
    UGvPicker Picker;
    UGvOptions Options;
    bool bPickerOpen = false;
    bool bOptionsOpen = false;
    bool bFrozen = false;
    bool bWeShowedCursor = false;
    TArray<FGvGhost> Ghosts;
    int Top = 0;
    FString PathA;      // picks are kept by file, so they survive a rescan
    FString PathB;
    FString DelArmPath;     // kept row armed for delete ("sure?"), by file
    float64 DelArmUntil = -1;
    float64 ReopenAt = -1;

    // watching
    bool bWatching = false;
    FGhostReplayData DataA;
    FGhostReplayData DataB;
    bool bTwo = false;
    FGvCine CineL;             // camera feel of the left picture
    FGvCine CineR;             // camera feel of the right picture (two ghosts)
    float64 LastMoveReal = 0;   // cinematic: when the ghost clock last moved
    float64 PrevClock = -1;
    float64 BarUntil = -1;      // cinematic: show our timeline until then
    // Perfect-hop flash: ghost-time of each ghost's last perfect hop sample.
    float64 HopFlashA = -100;
    float64 HopFlashB = -100;
    float64 SeenFrameTA = -1;
    float64 SeenFrameTB = -1;
    int FrameA = 0;
    int FrameB = 0;
    float64 LenA = 0;
    float64 LenB = 0;
    float64 ExactA = 0;         // exact ghost time shown in the name
    float64 ExactB = 0;
    float64 Clock = 0;
    float64 LastReal = 0;
    bool bPaused = false;
    float64 Speed = 1;
    float64 OffA = 0;           // mouse scrubbing: each side's own offset from the shared clock
    float64 OffB = 0;
    float64 ClockA = 0;
    float64 ClockB = 0;
    float64 LastA = 0;
    float64 LastB = 0;
    float64 BothDoneSince = -1;
    FString NameA;
    FString NameB;
    AGvCam CamL;
    AGvCam CamR;
    UGvScreen Screen;
    // Two-ghost watch: our two native input viewer clones (made once per watch) and the game's own viewer.
    UInputViewer ViewGame;
    UInputViewer ViewL;
    UInputViewer ViewR;
    ESlateVisibility VisViewGame;
    bool bViewGameHidden = false;
    UGvInputDriver InDrv;
    TArray<UTextBlock> KeysL;
    TArray<FSlateColor> KeyColsL;
    TArray<UTextBlock> KeysR;
    TArray<FSlateColor> KeyColsR;
    int LastKL = 0;
    int LastKR = 0;
    float64 NextViewTry = 0;
    bool bViewersShown = false;
    UTextureRenderTarget2D RT_L;
    UTextureRenderTarget2D RT_R;
    bool AppliedFill = false;      // layout the screen was built with
    bool AppliedCine = false;
    float64 AppliedFov = 0;    // field of view last set on the cameras
    // Game HUD speedometer hidden while watching (re-found by name; no stored widget pointers).
    bool bHudSpeedHidden = false;
    ESlateVisibility VisHudSpeed;
    bool bHaveSpeedSlot = false;
    bool bSpeedSpotPlaced = false;
    FAnchors HudSpeedAnchors;
    FVector2D HudSpeedAlign;
    FVector2D HudSpeedPos;
    FSlateFontInfo HudSpeedFont;
    float64 NextHudTry = 0;
    // Two-ghost watch: game HUD pieces hidden (re-found by name; no stored widget pointers).
    bool bHudTimerHidden = false;
    bool bHudSpeedoHidden = false;
    bool bHudWatchHidden = false;
    ESlateVisibility VisHudTimer;
    ESlateVisibility VisHudSpeedo;
    ESlateVisibility VisHudWatch;
    TArray<bool> KeyWas;

    UFUNCTION(BlueprintOverride)
    void OnWorldBeginPlay()
    {
        MuRegister("GhostView", "GhostView", GV_VERSION, "Watch one or two ghosts, side by side. Press F5 in a level to pick them.", this);
        if (MuIsOff("GhostView"))
            return;
        Map = Gameplay::GetCurrentLevelName(true);
        MapRaw = Gameplay::GetCurrentLevelName(false);
        if (Map.Contains("MainMenu"))
            return;
        Opt = Cast<UGvSave>(Gameplay::LoadGameFromSlot("GhostViewSettings", 0));
        if (Opt == nullptr)
            Opt = Cast<UGvSave>(Gameplay::CreateSaveGameObject(UGvSave::StaticClass()));
        System::SetTimer(this, n"Poll", 0.016, true);
    }

    void SaveOpt()
    {
        bOptDirty = false;
        if (!Gameplay::SaveGameToSlot(Opt, "GhostViewSettings", 0))
            Say("Settings could not be saved.");
    }

    // ------------------------------------------------------------------ files

    // Writes a ghost to Saved/GhostView/_watch/watch.json.gz (replaced each time); returns its path or "".
    FString WatchCopy(FGhostReplayData& G)
    {
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return "";
        FString Dir = GS.GetLocalGhostsRootDirectory().Replace("Ghosts", "GhostView") + "/_watch";
        GS.EnsureDirectoryExists(Dir);
        FString Base = Dir + "/watch.json.json";       // comes out as watch.json.gz (see KeepGhost)
        FString Ignored = "";
        EEasyJsonCompressionFormat Fmt = GS.DetectCompressionFormatFromPath(Dir + "/watch.json.gz", Ignored);
        if (!GS.SaveReplayDataWithOptionalCompression(G, Base, Fmt))
            return "";
        // Only the file we just wrote counts: an older leftover must never win (#27).
        TArray<FString> Have = GS.FindAllJsonFilesRecursive(Dir);
        FString Gz = Dir + "/watch.json.gz";
        FString Plain = Dir + "/watch.json.json";
        for (int i = 0; i < Have.Num(); i++)
        {
            if (Have[i] == Gz)
                return Have[i];
        }
        for (int i = 0; i < Have.Num(); i++)
        {
            if (Have[i] == Plain)
                return Have[i];
        }
        return "";
    }

    FString KeptDir()
    {
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return "";
        return GS.GetLocalGhostsRootDirectory().Replace("Ghosts", "GhostView") + "/" + Map;
    }

    float64 GhostSeconds(FGhostReplayData& G)
    {
        if (G.Metadata.RealTimeMilliseconds > 0)
            return G.Metadata.RealTimeMilliseconds / 1000.0;
        if (G.Metadata.TotalDurationSeconds > 0)
            return G.Metadata.TotalDurationSeconds;
        return G.Frames.Num() > 0 ? G.Frames[G.Frames.Num() - 1].TimeSeconds : 0.0;
    }

    // The ghost data only keeps the duration in 0.05 s steps (the game does not round-trip realTimeMs), but the game's
    // own files and the copies we keep carry the exact time in the name: ..._<ms>.json.gz. Use that when it is within
    // a sample or two of the duration (#86).
    float64 GhostSecondsAt(FGhostReplayData& G, FString Path)
    {
        float64 Dur = GhostSeconds(G);
        if (G.Metadata.RealTimeMilliseconds > 0)
            return Dur;
        int Base = Math::RoundToInt(Dur * 1000);
        for (int d = 0; d <= 80; d++)
        {
            int Up = Base + d;
            int Dn = Base - d;
            if (Path.Contains(f"_{Up}.json"))
                return Up / 1000.0;
            if (Path.Contains(f"_{Dn}.json"))
                return Dn / 1000.0;
        }
        return Dur;
    }

    // Exact times of the leaderboard rows on screen (#95). A ghost downloaded from the board only has its duration in
    // 0.05 s steps, but the game's leaderboard rows hold the exact time. Rows are remembered by run id, by name + step
    // and by step alone; a ghost is matched to a row the same ways. Every row also carries its board (level + mode
    // flags) and rows of another map are dropped (#22).
    TArray<FString> BoardIds;
    TArray<FString> BoardIdBoards;
    TArray<float64> BoardIdTimes;
    TArray<FString> BoardNames;
    TArray<FString> BoardNameBoards;
    TArray<float64> BoardNameTimes;
    TArray<int> BoardSteps;
    TArray<FString> BoardStepBoards;
    TArray<float64> BoardStepTimes;
    FString BoardMap;
    float64 NextBoardScan = 0;

    int StepOf(float64 T)
    {
        return Math::FloorToInt(T * 20.0 + 0.0001);
    }

    // Same rules as SameMapRecord, for a bare level name from a leaderboard row.
    bool LevelIsHere(FString Lv)
    {
        if (Lv.Len() == 0)
            return true;
        if (Lv == Map || Lv == MapRaw)
            return true;
        if (Opt != nullptr)
        {
            int Known = Opt.MapTitles.FindIndex(Map);
            if (Known >= 0 && Known < Opt.MapIds.Num() && Opt.MapIds[Known] == Lv)
                return true;
        }
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return false;
        FString Slot0 = GS.GetSlotTargetLevelInternal(0);
        FString Remote = GS.GetRemoteGhostKeyForCurrentLevel();
        return Lv.Len() > 3 && Lv.Contains("ws_") && (Slot0 == Lv || Remote.Contains(Lv));
    }

    FString BoardOf(ULeaderboardRowData Row)
    {
        FString Lv = Row.LeaderboardRowData.LevelName;
        bool bRoberta = Row.LeaderboardRowData.IsRobertaMode;
        bool bAll = Row.LeaderboardRowData.IsAllObjects;
        FString Rb = bRoberta ? "1" : "0";
        FString Ra = bAll ? "1" : "0";
        return f"{Lv}|{Rb}|{Ra}";
    }

    void ScanBoard()
    {
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (Now < NextBoardScan)
            return;
        NextBoardScan = Now + 3.0;
        if (BoardMap != Map)
        {
            // a new world/map: forget the old rows
            BoardMap = Map;
            BoardIds.Empty();
            BoardIdBoards.Empty();
            BoardIdTimes.Empty();
            BoardNames.Empty();
            BoardNameBoards.Empty();
            BoardNameTimes.Empty();
            BoardSteps.Empty();
            BoardStepBoards.Empty();
            BoardStepTimes.Empty();
        }
        TArray<UUserWidget> Ws;
        Widget::GetAllWidgetsOfClass(Ws, UUserWidget::StaticClass(), false);
        for (int w = 0; w < Ws.Num(); w++)
        {
            if (Ws[w] == nullptr)
                continue;
            TArray<UWidget> All;
            Ws[w].GetAllWidgets(All);
            for (int i = 0; i < All.Num(); i++)
            {
                UListView LV = Cast<UListView>(All[i]);
                if (LV == nullptr)
                    continue;
                TArray<UObject> Items = LV.GetListItems();
                for (int k = 0; k < Items.Num(); k++)
                {
                    ULeaderboardRowData Row = Cast<ULeaderboardRowData>(Items[k]);
                    if (Row == nullptr)
                        continue;
                    float64 Sec = Row.LeaderboardRowData.Time.TotalSeconds;
                    if (Sec <= 0)
                        continue;
                    if (!LevelIsHere(Row.LeaderboardRowData.LevelName))
                        continue;               // a row of another map is never remembered
                    FString Board = BoardOf(Row);
                    int Step = StepOf(Sec);
                    FString Id = Row.LeaderboardRowData.SpeedrunId;
                    if (Id.Len() > 0 && !BoardIds.Contains(Id))
                    {
                        BoardIds.Add(Id);
                        BoardIdBoards.Add(Board);
                        BoardIdTimes.Add(Sec);
                    }
                    FString Nm = Row.LeaderboardRowData.Name + f"|{Step}";
                    bool bHaveName = false;
                    for (int n = 0; n < BoardNames.Num(); n++)
                    {
                        if (BoardNames[n] == Nm && BoardNameBoards[n] == Board)
                            bHaveName = true;
                    }
                    if (!bHaveName)
                    {
                        BoardNames.Add(Nm);
                        BoardNameBoards.Add(Board);
                        BoardNameTimes.Add(Sec);
                    }
                    bool bHave = false;
                    for (int s = 0; s < BoardSteps.Num(); s++)
                    {
                        if (BoardSteps[s] == Step && BoardStepBoards[s] == Board && Math::Abs(BoardStepTimes[s] - Sec) < 0.0005)
                            bHave = true;
                    }
                    if (!bHave)
                    {
                        BoardSteps.Add(Step);
                        BoardStepBoards.Add(Board);
                        BoardStepTimes.Add(Sec);
                    }
                }
            }
        }
    }

    // The exact time of a downloaded ghost from the leaderboard rows seen so far, or -1.
    float64 BoardExact(FString RunId, FString Who, float64 Dur)
    {
        int Ix = RunId.Len() > 0 ? BoardIds.FindIndex(RunId) : -1;
        if (Ix >= 0 && Math::Abs(BoardIdTimes[Ix] - Dur) < 0.12)
            return BoardIdTimes[Ix];
        FString GhostBoard = Ix >= 0 ? BoardIdBoards[Ix] : "";   // the run id names the board
        int Step = Math::RoundToInt(Dur * 20.0);
        for (int d = 0; d <= 1; d++)
        {
            FString Key = Who + f"|{Step - d}";
            int Nx = -1;
            for (int n = 0; n < BoardNames.Num(); n++)
            {
                if (BoardNames[n] != Key || Math::Abs(BoardNameTimes[n] - Dur) >= 0.12)
                    continue;
                if (GhostBoard.Len() > 0 && BoardNameBoards[n] != GhostBoard)
                    continue;
                if (Nx >= 0 && BoardNameBoards[Nx] != BoardNameBoards[n])
                {
                    Nx = -2;                // two boards, same name and step: no answer
                    break;
                }
                Nx = n;
            }
            if (Nx >= 0)
                return BoardNameTimes[Nx];
        }
        int Hits = 0;
        float64 Found = -1;
        FString Only = "";
        for (int s = 0; s < BoardSteps.Num(); s++)
        {
            if ((BoardSteps[s] == Step || BoardSteps[s] == Step - 1) && Math::Abs(BoardStepTimes[s] - Dur) < 0.12)
            {
                if (GhostBoard.Len() > 0 && BoardStepBoards[s] != GhostBoard)
                    continue;
                Hits++;
                Found = BoardStepTimes[s];
                if (Only.Len() == 0)
                    Only = BoardStepBoards[s];
                else if (Only != BoardStepBoards[s])
                    Hits = 99;              // rows from two boards: do not guess
            }
        }
        return Hits == 1 ? Found : -1.0;
    }

    FString KeyOf(FGhostReplayData& G, FString Path)
    {
        return G.Metadata.RunId.Len() > 0 ? G.Metadata.RunId : Path;
    }

    FString TimeText(float64 T)
    {
        int Ms = Math::RoundToInt(Math::Max(T, 0.0) * 1000);
        int Sec = Math::FloorToInt(Ms / 1000.0);
        int Mi = Math::FloorToInt(Sec / 60.0);
        int S = Sec - Mi * 60;
        int R = Ms - Sec * 1000;
        FString SS = S < 10 ? f"0{S}" : f"{S}";
        FString RR = R < 10 ? f"00{R}" : (R < 100 ? f"0{R}" : f"{R}");
        return f"{Mi}:{SS}.{RR}";
    }

    // Files still to look at, a few per frame: loading many ghost files in one go takes too long for one
    // script call (the game stops it), so the list opens at once and fills in.
    TArray<FString> QFiles;
    TArray<int> QKinds;

    void Queue(TArray<FString> Files, int Kind)
    {
        for (int f = 0; f < Files.Num(); f++)
        {
            QFiles.Add(Files[f]);
            QKinds.Add(Kind);
        }
    }

    void QueueOne(FString File, int Kind)
    {
        QFiles.Add(File);
        QKinds.Add(Kind);
    }

    // Index tier of a queue kind: 0 kept, 1 local (yours), 2 downloaded, 3 workshop local (yours).
    int TierOfQueue(int Kind)
    {
        if (Kind == 0)
            return GV_TIER_KEPT;
        if (Kind == 2)
            return GV_TIER_DOWNLOADED;
        return GV_TIER_LOCAL;
    }

    // Takes files off the queue; at most MaxLoads of them need a real load (the others come from the shared index).
    void PumpScan(int MaxLoads)
    {
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        int Loads = 0;
        while (QFiles.Num() > 0 && Loads < MaxLoads)
        {
            FString File = QFiles[0];
            int Kind = QKinds[0];
            QFiles.RemoveAt(0);
            QKinds.RemoveAt(0);
            FGvGhost C;
            C.Path = File;
            C.Kind = -1;
            int Row = MuGhostIndexFind(File);
            if (Row >= 0)
            {
                // Already parsed once: rebuild the list entry from its index row (no file load).
                int Tier = MuGhostIndexTierAt(Row);
                int ListKind = Tier == GV_TIER_KEPT ? 0 : (Tier == GV_TIER_LOCAL ? 1 : (Tier == GV_TIER_DOWNLOADED ? 2 : -1));
                if (ListKind >= 0 && MuGhostIndexKeptAt(Row) && (Kind < 2 || SameMapRecord(GS, MuGhostIndexMapAt(Row))))
                {
                    int Ms = MuGhostIndexMsAt(Row);
                    C.Kind = ListKind;
                    C.Who = MuGhostIndexPlayerAt(Row);
                    if (ListKind == 1)
                        C.Who = "You";
                    C.Time = Ms >= 0 ? Ms / 1000.0 : 0.0;
                    C.Key = MuGhostIndexKeyAt(Row);
                }
            }
            else
            {
                Loads++;
                FGhostReplayData G;
                FString R = "";
                FString E = "";
                bool bLoad = GS != nullptr && GS.LoadReplayFromFile(File, G, R, E);
                bool bWatch = bLoad && G.Frames.Num() >= 2;
                bool bHere = bLoad && (Kind < 2 || SameMapRecord(GS, G.Metadata.LevelName));
                int Ms = bLoad ? Math::RoundToInt(GhostSecondsAt(G, File) * 1000) : -1;
                FString MapName = "";
                FString Key = File;
                FString Who = "";
                if (bLoad)
                {
                    MapName = G.Metadata.LevelName;
                    Key = KeyOf(G, File);
                    Who = G.Metadata.PlayerName;
                }
                // No file-size API is bound in the kit: -1 = path-only key (ghost files are write-once).
                MuGhostIndexMark(File, -1, TierOfQueue(Kind), MapName, Key, Who, Ms, bWatch);
                if (bWatch && bHere)
                {
                    C.Kind = Kind == 3 ? 1 : Kind;
                    C.Who = Kind == 1 || Kind == 3 ? "You" : G.Metadata.PlayerName;
                    C.Time = GhostSecondsAt(G, File);
                    C.Key = KeyOf(G, File);
                }
            }
            if (C.Kind < 0)
                continue;
            bool bHave = false;
            for (int g = 0; g < Ghosts.Num(); g++)
            {
                if (Ghosts[g].Key == C.Key)
                    bHave = true;
            }
            if (!bHave)
            {
                C.Age = AgeOf(C.Key);
                Ghosts.Add(C);
            }
        }
        SortGhosts();
        if (QFiles.Num() == 0)
        {
            CheckPicks();
            if (bSeenDirty)
            {
                bSeenDirty = false;
                SaveOpt();
            }
            MuGhostIndexFlush();
        }
    }

    bool bSeenDirty = false;

    int AgeOf(FString Key)
    {
        int i = Opt.SeenKeys.FindIndex(Key);
        if (i < 0)
        {
            Opt.SeenKeys.Add(Key);
            bSeenDirty = true;
            i = Opt.SeenKeys.Num() - 1;
        }
        return i;
    }

    // True if ghost X goes above ghost Y in the list.
    bool Above(FGvGhost& X, FGvGhost& Y)
    {
        bool b = false;
        bool bSame = false;
        if (Opt.SortBy == 0)
        {
            FString x = X.Who.ToLower();
            FString y = Y.Who.ToLower();
            b = x < y;
            bSame = x == y;
        }
        else if (Opt.SortBy == 1)
        {
            b = X.Time < Y.Time;
            bSame = X.Time == Y.Time;
        }
        else
        {
            b = X.Age > Y.Age;
            bSame = X.Age == Y.Age;
        }
        if (bSame)
            return false;
        return Opt.bSortFlip ? !b : b;
    }

    void SortGhosts()
    {
        for (int i = 1; i < Ghosts.Num(); i++)
        {
            FGvGhost G = Ghosts[i];
            int j = i - 1;
            while (j >= 0 && Above(G, Ghosts[j]))
            {
                Ghosts[j + 1] = Ghosts[j];
                j--;
            }
            Ghosts[j + 1] = G;
        }
    }

    void SetSort(int By)
    {
        DisarmDel();
        if (Opt.SortBy == By)
            Opt.bSortFlip = !Opt.bSortFlip;
        else
        {
            Opt.SortBy = By;
            Opt.bSortFlip = false;
        }
        SaveOpt();
        SortGhosts();
        RefreshPicker();
    }

    UFUNCTION() void OnSort0() { if (!bOptionsOpen) SetSort(0); }
    UFUNCTION() void OnSort1() { if (!bOptionsOpen) SetSort(1); }
    UFUNCTION() void OnSort2() { if (!bOptionsOpen) SetSort(2); }

    void ScanGhosts()
    {
        Ghosts.Empty();
        QFiles.Empty();
        QKinds.Empty();
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return;
        Queue(GS.FindAllJsonFilesRecursive(KeptDir()), 0);
        Queue(GS.FindAllJsonFilesRecursive(GS.GetLocalGhostsRootDirectory() + "/" + Map), 1);
        Queue(WorkshopLocal(GS), 3);
        Queue(GS.FindAllJsonFilesRecursive(GS.GetDownloadedGhostDirectory()), 2);
        PumpScan(2);
    }

    // Workshop maps keep your own ghost in Ghosts/ws_<id>/..., not in a folder named like the map.
    // These are looked at too; only the ones whose level is this map are listed (Kind 3 = yours, checked by level).
    TArray<FString> WorkshopLocal(UGhostReplaySubsystem GS)
    {
        TArray<FString> Out;
        TArray<FString> All = GS.FindAllJsonFilesRecursive(GS.GetLocalGhostsRootDirectory());
        for (int i = 0; i < All.Num(); i++)
        {
            if (All[i].Contains("/ws_") || All[i].Contains("\\ws_"))
                Out.Add(All[i]);
        }
        return Out;
    }

    // Picks whose file is gone are dropped (once every file has been looked at).
    void CheckPicks()
    {
        if (IndexOf(PathA) < 0)
        {
            PathA = PathB;
            PathB = "";
        }
        if (IndexOf(PathA) < 0)
            PathA = "";
        if (IndexOf(PathB) < 0)
            PathB = "";
    }

    int IndexOf(FString Path)
    {
        if (Path.Len() == 0)
            return -1;
        for (int i = 0; i < Ghosts.Num(); i++)
        {
            if (Ghosts[i].Path == Path)
                return i;
        }
        return -1;
    }

    // ------------------------------------------------------------------ main loop

    bool Pressed(APlayerController PC, FKey K, int Slot)
    {
        while (KeyWas.Num() <= Slot)
            KeyWas.Add(false);
        bool bDown = PC.IsInputKeyDown(K);
        bool bHit = bDown && !KeyWas[Slot];
        KeyWas[Slot] = bDown;
        return bHit;
    }

    UFUNCTION()
    void Poll()
    {
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        float64 Now = Gameplay::GetRealTimeSeconds();
        FlushOpt(false);          // at most one save per typing burst, not per keystroke
        DragTick(PC);
        if (bWatching)
        {
            WatchTick(PC, Now);
            return;
        }
        if (ReopenAt > 0 && Now >= ReopenAt)
        {
            ReopenAt = -1;
            SetPicker(true);
        }
        if (Pressed(PC, EKeys::F5, 0))
        {
            SetPicker(!bPickerOpen);
            return;
        }
        // Esc with the list open: the game opens its pause menu as normal, and the list closes, handing the
        // pause to the game's menu. When that menu is closed again, undo whatever of our pause is left.
        bool bMenuNow = IsInPauseMenu();
        bool bMenuRose = bMenuNow && !bMenuWas;
        bool bMenuFell = !bMenuNow && bMenuWas;
        bMenuWas = bMenuNow;
        // F5 pressed inside the pause menu opened the list over it: Esc closing the menu closes the list too.
        if (bPickerOpen && bMenuFell)
        {
            bWePaused = false;
            bWePausedTimer = false;
            SetPicker(false);
            return;
        }
        if (bPickerOpen && bMenuRose)
        {
            bHanded = true;
            bHandedTimer = bWePausedTimer;
            bWePaused = false;
            bWePausedTimer = false;
            bHandedCursor = bWeShowedCursor;
            bWeShowedCursor = false;       // leave the cursor to the menu while it is open
            bTyping = false;
            SetPicker(false);
            return;
        }
        if (bHanded && !bMenuNow)
        {
            bHanded = false;
            if (Gameplay::IsGamePaused())
                Gameplay::SetGamePaused(false);
            UNewVholumeGameInstance GIh = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
            if (bHandedTimer && GIh != nullptr && !GIh.IsRunClockActive())
                GIh.ResumeTimer();
            bHandedTimer = false;
            // Give back the cursor / input mode the list had taken (the game's menu does not undo ours).
            if (bHandedCursor && PC.bShowMouseCursor)
            {
                PC.bShowMouseCursor = false;
                Widget::SetInputMode_GameOnly(PC);
            }
            bHandedCursor = false;
            if (bFrozen)
                Freeze(false);
        }
        // Something else unpaused the world while the list was open: close the list.
        if (bPickerOpen && bWePaused && !Gameplay::IsGamePaused())
        {
            bWePaused = false;
            bWePausedTimer = false;
            SetPicker(false);
            return;
        }
        if (bPickerOpen)
        {
            if (TypeTick(PC))
            {
                RefreshPicker();
                return;
            }
            if (Pressed(PC, EKeys::Escape, 1))
            {
                if (bOptionsOpen)
                    SetOptions(false);
                return;
            }
            if (PC.WasInputKeyJustPressed(EKeys::MouseScrollUp))
                Top = Math::Max(0, Top - 3);
            if (PC.WasInputKeyJustPressed(EKeys::MouseScrollDown))
                Top = Math::Clamp(Top + 3, 0, Math::Max(0, Ghosts.Num() - GV_ROWS));
            if (QFiles.Num() > 0)
                PumpScan(2);
            RefreshPicker();
            if (bOptionsOpen)
                RefreshOptions();
            return;
        }
        KeepTick(PC, Now);
    }

    // ------------------------------------------------------------------ keep button

    void KeepTick(APlayerController PC, float64 Now)
    {
        bool bMouse = PC.bShowMouseCursor;
        if (bMouse && (!bMouseWas || Now >= NextKeepScan))
        {
            NextKeepScan = Now + 1.5;
            FindKeepable();
        }
        bMouseWas = bMouse;
        bool bShow = bMouse && KeepPath.Len() > 0;
        if (!bShow)
        {
            if (Keep != nullptr)
                Keep.SetVisibility(ESlateVisibility::Collapsed);
            return;
        }
        if (Keep == nullptr)
        {
            Keep = Cast<UGvKeep>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UGvKeep::StaticClass()), PC));
            Keep.Build(this);
            Keep.AddToViewport(500);
            NextKeepScan = 0;
        }
        Keep.SetVisibility(ESlateVisibility::SelfHitTestInvisible);
        bool bHover = Keep.Btn.IsHovered();
        Keep.Label.SetColorAndOpacity(FSlateColor(FLinearColor(1, 1, 1, bHover ? 0.95 : 0.4)));
        Keep.Bg.SetColorAndOpacity(FLinearColor(1, 1, 1, bHover ? 0.16 : 0.07));
    }

    // The leaderboard ghost loaded right now for this map, if it is not kept yet.
    void FindKeepable()
    {
        KeepPath = "";
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return;
        // Which ghosts are kept already, for this map: rows of the shared ghost index in GhostView's keep folder.
        if (KeptKeys.Num() == 0)
        {
            // Kept files from before the index existed (or never listed in the picker) are indexed first, one per call.
            TArray<FString> KeptFiles = GS.FindAllJsonFilesRecursive(KeptDir());
            for (int f = 0; f < KeptFiles.Num(); f++)
            {
                if (!MuGhostIndexHasFresh(KeptFiles[f], -1))
                {
                    QueueOne(KeptFiles[f], 0);
                    PumpScan(1);
                    NextKeepScan = 0;       // next file on the next frame
                    return;
                }
            }
            for (int r = 0; r < MuGhostIndexCount(); r++)
            {
                if (MuGhostIndexTierAt(r) == GV_TIER_KEPT && SameMapRecord(GS, MuGhostIndexMapAt(r)))
                    KeptKeys.Add(MuGhostIndexKeyAt(r));
            }
            KeptKeys.Add("-");
        }
        ScanBoard();
        TArray<FString> Down = GS.FindAllJsonFilesRecursive(GS.GetDownloadedGhostDirectory());
        TArray<int> DownKinds;
        for (int f = 0; f < Down.Num(); f++)
            DownKinds.Add(2);
        TArray<FString> Work = WorkshopLocal(GS);
        for (int f = 0; f < Work.Num(); f++)
        {
            Down.Add(Work[f]);
            DownKinds.Add(3);
        }
        // Every downloaded / workshop file is put in the shared index once: loading every downloaded ghost each
        // time made the menus slow. One new file per call: the button stays hidden until the whole folder is known.
        for (int f = 0; f < Down.Num(); f++)
        {
            // -1 = path-only key (no file-size API is bound; ghost files are write-once).
            if (!MuGhostIndexHasFresh(Down[f], -1))
            {
                QueueOne(Down[f], DownKinds[f]);
                PumpScan(1);
                NextKeepScan = 0;
                return;
            }
        }
        // Every downloaded ghost is known: offer the one on screen, else the first free one.
        float64 Shown = ShownTime();
        int Pick = -1;
        int Fallback = -1;
        FString PickPath = "";
        FString FallbackPath = "";
        bool bShownKept = false;
        for (int f = 0; f < Down.Num(); f++)
        {
            int Row = MuGhostIndexFind(Down[f]);
            if (Row < 0 || !MuGhostIndexKeptAt(Row))
                continue;
            if (!SameMapRecord(GS, MuGhostIndexMapAt(Row)))
                continue;
            bool bKept = KeptKeys.Contains(MuGhostIndexKeyAt(Row));
            if (IsShown(Row, Shown))
            {
                if (bKept)
                    bShownKept = true;
                else if (Pick < 0)
                {
                    Pick = Row;
                    PickPath = Down[f];
                }
            }
            if (!bKept && Fallback < 0)
            {
                Fallback = Row;
                FallbackPath = Down[f];
            }
        }
        if (Pick < 0)
        {
            if (bShownKept)
                return;         // the ghost on screen is kept already: offer nothing rather than another ghost
            Pick = Fallback;
            PickPath = FallbackPath;
        }
        if (Pick < 0)
            return;
        KeepPath = PickPath;
        if (Keep != nullptr)
        {
            int Ms = MuGhostIndexMsAt(Pick);
            float64 Bx = IsShown(Pick, Shown) ? Shown : BoardExact(MuGhostIndexKeyAt(Pick), MuGhostIndexPlayerAt(Pick), Ms >= 0 ? Ms / 1000.0 : 0.0);
            FString T = TimeText(Bx > 0 ? Bx : (Ms >= 0 ? Ms / 1000.0 : 0.0));
            Keep.Set(Keep.Label, f"keep ghost   {T}", FLinearColor(1, 1, 1, 0.4));
        }
    }

    // The exact time of the ghost the game's ghost viewer is showing right now, or -1 when it shows none.
    float64 ShownTime()
    {
        UNewVholumeGameInstance GI = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
        if (GI == nullptr || !GI.IsInGhostReplayPOV())
            return -1;
        return GI.GetGhostPOVTotalDuration();
    }

    // True when an indexed ghost is the one on screen: its duration (0.05 s steps) matches the shown one.
    bool IsShown(int Row, float64 Shown)
    {
        int Ms = MuGhostIndexMsAt(Row);
        return Shown > 0 && Ms > 0 && Math::Abs(Ms / 1000.0 - Shown) < 0.06;
    }

    // True when a ghost belongs to the map we are in. Workshop maps: the ghost's level is ws_<id> while the level here
    // is called by its title, so the game's own ghost slot / leaderboard key is asked for the id, and it is remembered.
    bool SameMapRecord(UGhostReplaySubsystem GS, FString Lv)
    {
        if (Lv == Map || Lv == MapRaw)
            return true;
        int Known = Opt.MapTitles.FindIndex(Map);
        if (Known >= 0 && Known < Opt.MapIds.Num() && Opt.MapIds[Known] == Lv)   // old or hand-edited save: lists out of step
            return true;
        FString Slot0 = GS.GetSlotTargetLevelInternal(0);
        FString Remote = GS.GetRemoteGhostKeyForCurrentLevel();
        if (Lv.Len() > 3 && Lv.Contains("ws_") && (Slot0 == Lv || Remote.Contains(Lv)))
        {
            if (Known < 0)
            {
                Opt.MapTitles.Add(Map);
                Opt.MapIds.Add(Lv);
                SaveOpt();
            }
            return true;
        }
        return false;
    }

    UFUNCTION()
    void OnKeep()
    {
        if (KeepPath.Len() > 0 && SaveCopy(KeepPath))
        {
            KeepPath = "";
            NextKeepScan = 0;
        }
    }

    bool SaveCopy(FString Path)
    {
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return false;
        FGhostReplayData G;
        FString R = "";
        FString E = "";
        if (!GS.LoadReplayFromFile(Path, G, R, E))
            return false;
        FString Dir = KeptDir();
        GS.EnsureDirectoryExists(Dir);
        FString Who = G.Metadata.PlayerName.Replace(" ", "_").Replace("/", "_").Replace("\\", "_").Replace(":", "_").Replace("*", "_").Replace("?", "_").Replace("|", "_").Replace("\"", "_").Replace("<", "_").Replace(">", "_");
        float64 Exact = GhostSecondsAt(G, Path);
        ScanBoard();
        float64 Bx = BoardExact(G.Metadata.RunId, G.Metadata.PlayerName, GhostSeconds(G));
        if (Bx > 0 && Math::Abs(Exact - GhostSeconds(G)) < 0.0005)
            Exact = Bx;
        int Ms = Math::RoundToInt(Exact * 1000);
        // The game's save swaps the last extension for ".gz" (X.json -> X.gz), and its file search only finds
        // .json / .json.gz: so hand it X.json.json, which comes out as X.json.gz.
        FString Base = f"{Dir}/{Who}_{Ms}.json.json";
        // Two different ghosts can share a name: same player name and same time (a tie, two players called
        // the same, or names that clean up to the same text). The second keep would overwrite the first, so
        // when that name is already taken add the run id to tell the files apart.
        TArray<FString> Kept = GS.FindAllJsonFilesRecursive(Dir);
        for (int k = 0; k < Kept.Num(); k++)
        {
            if (Kept[k].Contains(f"{Who}_{Ms}.json"))
            {
                FString Tag = G.Metadata.RunId.Replace("-", "");
                if (Tag.Len() > 0)
                    Base = f"{Dir}/{Who}_{Ms}_{Tag}.json.json";
                break;
            }
        }
        FString Ignored = "";
        EEasyJsonCompressionFormat Fmt = GS.DetectCompressionFormatFromPath(Base + ".gz", Ignored);
        if (!GS.SaveReplayDataWithOptionalCompression(G, Base, Fmt))
            return false;
        FString Key = KeyOf(G, Path);
        KeptKeys.Add(Key);
        FString Written = Base;
        if (FPaths::FileExists(Base + ".gz"))
            Written = Base + ".gz";
        // No file-size API is bound in the kit: -1 = path-only key (ghost files are write-once).
        MuGhostIndexMark(Written, -1, GV_TIER_KEPT, G.Metadata.LevelName, Key, G.Metadata.PlayerName, Ms, true);
        MuGhostIndexFlush();
        return true;
    }

    // ------------------------------------------------------------------ list

    // While the list is open the player can't move or look (not a pause: timers stop while paused).
    void Freeze(bool b)
    {
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr || b == bFrozen)
            return;
        PC.SetIgnoreMoveInput(b);
        PC.SetIgnoreLookInput(b);
        bFrozen = b;
    }

    bool bWePaused = false;
    bool bHanded = false;
    bool bMenuWas = false;
    bool bHandedCursor = false;
    bool bHandedTimer = false;
    bool bWePausedTimer = false;

    void SetPicker(bool bOpen)
    {
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (bOpen && Picker == nullptr)
        {
            Picker = Cast<UGvPicker>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UGvPicker::StaticClass()), PC));
            Picker.Build(this);
            Picker.AddToViewport(400);
        }
        bPickerOpen = bOpen;
        if (!bOpen)
        {
            FlushOpt(true);
            MuGhostIndexFlush();
            bWatchMenu = false;
            if (MoveWho != 0)
                CancelMove();
            SetOptions(false);
        }
        if (!bOpen && bSlotUsed)
        {
            bSlotUsed = false;
            GiveSlotBack();
        }
        if (bOpen)
        {
            HideKeep();
            ScanGhosts();
            Top = 0;
            RefreshPicker();
        }
        if (Picker != nullptr)
        {
            // Closed = invisible and click-through but still on screen, so its Tick keeps running while the
            // game is paused (it undoes our pause after the game's pause menu was used over the list).
            Picker.SetVisibility(bOpen ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::HitTestInvisible);
            Picker.Panel.SetVisibility(bOpen ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
        }
        Freeze(bOpen);
        // Pause the world and the run timer while the list is open, (so nothing,
        // the mouse wheel included, can start the run behind the list). Closing undoes exactly this.
        UNewVholumeGameInstance GIp = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
        if (bOpen && !bWePaused && !Gameplay::IsGamePaused())
        {
            Gameplay::SetGamePaused(true);
            bWePaused = true;
            bWePausedTimer = GIp != nullptr && GIp.IsRunClockActive();
            if (bWePausedTimer)
                GIp.PauseTimer();
        }
        else if (!bOpen && bWePaused)
        {
            Gameplay::SetGamePaused(false);
            bWePaused = false;
            if (bWePausedTimer && GIp != nullptr)
                GIp.ResumeTimer();
            bWePausedTimer = false;
        }
        if (PC != nullptr)
        {
            if (bOpen && !PC.bShowMouseCursor)
            {
                PC.bShowMouseCursor = true;
                bWeShowedCursor = true;
                Widget::SetInputMode_GameAndUIEx(PC);
            }
            else if (!bOpen && bWeShowedCursor)
            {
                PC.bShowMouseCursor = false;
                bWeShowedCursor = false;
                Widget::SetInputMode_GameOnly(PC);
            }
        }
    }

    // F5 while watching: the list (and Settings) open over the picture and the ghost is paused; closing it plays on.
    bool bWatchMenu = false;

    void OpenWatchMenu()
    {
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        if (Picker == nullptr)
        {
            Picker = Cast<UGvPicker>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UGvPicker::StaticClass()), PC));
            Picker.Build(this);
            Picker.AddToViewport(400);
        }
        bWatchMenu = true;
        bPickerOpen = true;
        HideKeep();
        ScanGhosts();
        Top = 0;
        RefreshPicker();
        Picker.SetVisibility(ESlateVisibility::SelfHitTestInvisible);
        Picker.Panel.SetVisibility(ESlateVisibility::SelfHitTestInvisible);
        if (!bWePaused && !Gameplay::IsGamePaused())
        {
            Gameplay::SetGamePaused(true);
            bWePaused = true;
        }
        if (!PC.bShowMouseCursor)
        {
            PC.bShowMouseCursor = true;
            bWeShowedCursor = true;
            Widget::SetInputMode_GameAndUIEx(PC);
        }
    }

    void CloseWatchMenu()
    {
        APlayerController PC = Gameplay::GetPlayerController(0);
        FlushOpt(true);
        MuGhostIndexFlush();
        bWatchMenu = false;
        bPickerOpen = false;
        if (MoveWho != 0)
            CancelMove();
        SetOptions(false);
        if (Picker != nullptr)
        {
            Picker.SetVisibility(ESlateVisibility::HitTestInvisible);
            Picker.Panel.SetVisibility(ESlateVisibility::Collapsed);
        }
        if (bWePaused)
        {
            Gameplay::SetGamePaused(false);
            bWePaused = false;
        }
        if (PC != nullptr && bWeShowedCursor)
        {
            PC.bShowMouseCursor = false;
            bWeShowedCursor = false;
            Widget::SetInputMode_GameOnly(PC);
        }
    }

    // Moving the windows: press on empty background and drag. The offsets are kept while the game runs.
    int DragWho = 0;
    float64 DragLast = -1;
    FVector2D DragFrom;
    FVector2D PickerOff;
    FVector2D OptOff;

    void BeginDrag(int Who)
    {
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        DragWho = Who;
        DragFrom = Who == 1 ? PickerOff : OptOff;
        DragLast = -1;
    }

    // The faint keep button is hidden while the list or a watch is open.
    void HideKeep()
    {
        if (Keep != nullptr)
            Keep.SetVisibility(ESlateVisibility::Collapsed);
    }

    // Move button: arrow keys move the window, Save (or Enter) keeps the place, Cancel puts it back.
    int MoveWho = 0;
    FVector2D MoveBack;
    float64 MoveLast = 0;

    void SetMoveUi()
    {
        if (Picker != nullptr && Picker.MoveTx != nullptr)
        {
            Picker.Set(Picker.MoveTx, MoveWho == 1 ? "Save" : "Move", MoveWho == 1 ? GvGreen() : GvWhite());
            Picker.CancelCv.SetVisibility(MoveWho == 1 ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
            Picker.MoveHint.SetVisibility(MoveWho == 1 ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        }
        if (Options != nullptr && Options.MoveTx != nullptr)
        {
            Options.Set(Options.MoveTx, MoveWho == 2 ? "Save" : "Move", MoveWho == 2 ? GvGreen() : GvWhite());
            Options.CancelCv.SetVisibility(MoveWho == 2 ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
            Options.MoveHint.SetVisibility(MoveWho == 2 ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        }
    }

    void SaveMove()
    {
        Opt.PickX = Math::RoundToInt(PickerOff.X);
        Opt.PickY = Math::RoundToInt(PickerOff.Y);
        Opt.OptX = Math::RoundToInt(OptOff.X);
        Opt.OptY = Math::RoundToInt(OptOff.Y);
        SaveOpt();
        MoveWho = 0;
        SetMoveUi();
    }

    void CancelMove()
    {
        if (MoveWho == 1)
            PickerOff = MoveBack;
        else if (MoveWho == 2)
            OptOff = MoveBack;
        MoveWho = 0;
        SetMoveUi();
    }

    void ToggleMove(int Who)
    {
        if (MoveWho == Who)
        {
            SaveMove();
            return;
        }
        if (MoveWho != 0)
            SaveMove();
        MoveWho = Who;
        MoveBack = Who == 1 ? PickerOff : OptOff;
        MoveLast = Gameplay::GetRealTimeSeconds();
        SetMoveUi();
    }

    UFUNCTION() void OnMovePicker() { DisarmDel(); ToggleMove(1); }
    UFUNCTION() void OnMoveOpts() { DisarmDel(); ToggleMove(2); }
    UFUNCTION() void OnMoveCancelP() { DisarmDel(); CancelMove(); }
    UFUNCTION() void OnMoveCancelO() { DisarmDel(); CancelMove(); }

    bool bOffInit = false;

    UFUNCTION() void OnDragEnd() { DragWho = 0; }
    UFUNCTION() void OnDragPicker() { DisarmDel(); BeginDrag(1); }
    UFUNCTION() void OnDragOpts() { DisarmDel(); BeginDrag(2); }

    void DragTick(APlayerController PC)
    {
        if (!bOffInit && Opt != nullptr)
        {
            bOffInit = true;
            PickerOff = FVector2D(Opt.PickX, Opt.PickY);
            OptOff = FVector2D(Opt.OptX, Opt.OptY);
        }
        if (MoveWho != 0)
        {
            float64 Tm = Gameplay::GetRealTimeSeconds();
            float64 Dtm = Math::Clamp(Tm - MoveLast, 0.0, 0.1);
            MoveLast = Tm;
            float64 Dx = (PC.IsInputKeyDown(EKeys::Right) ? 1.0 : 0.0) - (PC.IsInputKeyDown(EKeys::Left) ? 1.0 : 0.0);
            float64 Dy = (PC.IsInputKeyDown(EKeys::Down) ? 1.0 : 0.0) - (PC.IsInputKeyDown(EKeys::Up) ? 1.0 : 0.0);
            FVector2D Cur = MoveWho == 1 ? PickerOff : OptOff;
            Cur = FVector2D(Math::Clamp(Cur.X + Dx * 450.0 * Dtm, -900.0, 900.0), Math::Clamp(Cur.Y + Dy * 450.0 * Dtm, -500.0, 500.0));
            if (MoveWho == 1)
                PickerOff = Cur;
            else
                OptOff = Cur;
            if (Pressed(PC, EKeys::Enter, 30))
                SaveMove();
        }
        if (DragWho != 0)
        {
            // The button ends the drag itself when the mouse is let go (the game's key state is not reliable over a widget).
            if (!PC.bShowMouseCursor)
                DragWho = 0;
            else
            {
                // The game hides the cursor and holds it still while a button is held, so the cursor position does
                // not move: use how far the mouse moved each frame instead.
                float32 X = 0;
                float32 Y = 0;
                float64 Tn = Gameplay::GetRealTimeSeconds();
                if (Tn != DragLast)
                {
                    PC.GetInputMouseDelta(X, Y);
                    DragLast = Tn;
                }
                DragFrom = FVector2D(Math::Clamp(DragFrom.X + X, -900.0, 900.0), Math::Clamp(DragFrom.Y - Y, -500.0, 500.0));
                FVector2D N = DragFrom;
                if (DragWho == 1)
                    PickerOff = N;
                else
                    OptOff = N;
            }
        }
        if (Picker != nullptr && Picker.Panel != nullptr)
        {
            UCanvasPanelSlot S = Cast<UCanvasPanelSlot>(Picker.Panel.Slot);
            if (S != nullptr)
                S.SetPosition(PickerOff);
        }
        if (Options != nullptr && Options.Panel != nullptr)
        {
            UCanvasPanelSlot S2 = Cast<UCanvasPanelSlot>(Options.Panel.Slot);
            if (S2 != nullptr)
                S2.SetPosition(OptOff);
        }
    }

    void RefreshPicker()
    {
        if (Picker == nullptr)
            return;
        float64 NowD = Gameplay::GetRealTimeSeconds();
        if (DelArmPath.Len() > 0 && (NowD > DelArmUntil || IndexOf(DelArmPath) < 0))
        {
            DelArmPath = "";
            DelArmUntil = -1;
        }
        int N = Ghosts.Num();
        int A = IndexOf(PathA);
        int B = IndexOf(PathB);
        for (int b = 0; b < 3; b++)
        {
            bool bOn = Opt.SortBy == b;
            bool bF = bOn && Opt.bSortFlip;
            FString L = b == 0 ? (bF ? "Name  Z-A" : "Name  A-Z") : (b == 1 ? (bF ? "Time  slowest" : "Time  fastest") : (bF ? "Date  oldest" : "Date  newest"));
            Picker.Set(Picker.Sorts[b], L, bOn ? GvGold() : GvGrey());
        }
        Picker.Set(Picker.Sub, N == 0 ? "No ghosts for this map yet. Load one from the leaderboard and click keep ghost."
            : "Pick one ghost to watch, or two to watch side by side. Click again to unselect.", GvGrey());
        for (int i = 0; i < GV_ROWS; i++)
        {
            int k = Top + i;
            bool bShow = k < N;
            Picker.RowHit[i].SetVisibility(bShow ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
            if (!bShow)
            {
                Picker.Set(Picker.Rows[i], "", GvWhite());
                Picker.RowBg[i].SetColorAndOpacity(FLinearColor(1, 1, 1, 0));
                Picker.DelHit[i].SetVisibility(ESlateVisibility::Collapsed);
                Picker.DelBg[i].SetVisibility(ESlateVisibility::Collapsed);
                Picker.DelTx[i].SetVisibility(ESlateVisibility::Collapsed);
                continue;
            }
            FString Kind = Ghosts[k].Kind == 0 ? "kept" : (Ghosts[k].Kind == 1 ? "yours" : "leaderboard");
            FString Mark = k == A ? "1" : (k == B ? "2" : "-");
            FString T = TimeText(Ghosts[k].Time);
            FString Who = Ghosts[k].Who;
            FLinearColor C = k == A ? GvBlue() : (k == B ? GvGold() : GvWhite());
            FString Note = NoteOf(Ghosts[k].Key);
            bool bEditing = k == A && B < 0;
            FString Tail = (Note.Len() > 0 && !bEditing) ? "    " + Note : "";
            Picker.Set(Picker.Rows[i], f"{Mark}    {T}    {Who}    ({Kind})" + Tail, C);
            bool bHover = !bOptionsOpen && Picker.RowHit[i].IsHovered();
            Picker.RowBg[i].SetColorAndOpacity(FLinearColor(1, 1, 1, k == A || k == B ? 0.05 : (bHover ? 0.07 : 0)));
            if (Ghosts[k].Kind == 0)
            {
                bool bArm = DelArmPath == Ghosts[k].Path;
                FString DelLabel = "x";
                FLinearColor DelCol = GvGrey();
                if (bArm)
                {
                    DelLabel = "sure?";
                    DelCol = GvGold();
                }
                bool bDelHover = !bOptionsOpen && Picker.DelHit[i].IsHovered();
                Picker.DelHit[i].SetVisibility(ESlateVisibility::Visible);
                Picker.DelBg[i].SetVisibility(ESlateVisibility::SelfHitTestInvisible);
                Picker.DelTx[i].SetVisibility(ESlateVisibility::SelfHitTestInvisible);
                Picker.Set(Picker.DelTx[i], DelLabel, DelCol);
                Picker.DelBg[i].SetColorAndOpacity(FLinearColor(1, 1, 1, bArm ? 0.22 : (bDelHover ? 0.16 : 0.08)));
            }
            else
            {
                Picker.DelHit[i].SetVisibility(ESlateVisibility::Collapsed);
                Picker.DelBg[i].SetVisibility(ESlateVisibility::Collapsed);
                Picker.DelTx[i].SetVisibility(ESlateVisibility::Collapsed);
            }
        }
        RefreshNote(A, B);
        Picker.Set(Picker.Btns[0], "Watch", A >= 0 ? GvWhite() : GvGrey());
        Picker.Set(Picker.Btns[1], bLive ? "Compare: on" : "Compare: off", B >= 0 ? GvWhite() : GvGrey());
        Picker.Set(Picker.Btns[2], Opt.bCinematic ? "Cinematic: on" : "Cinematic: off", Opt.bCinematic ? GvGreen() : GvWhite());
        Picker.Set(Picker.Btns[3], "Settings", GvWhite());
        Picker.Set(Picker.Btns[4], "Close (F5)", GvWhite());
        if (bLive && CalNote.Len() > 0 && A >= 0 && B >= 0)
            Picker.Set(Picker.Sub, CalNote, GvGreen());
        int Left = QFiles.Num();
        if (SayUntil > Gameplay::GetRealTimeSeconds())
            Picker.Set(Picker.Foot, SayText, GvGold());
        else if (Left > 0)
            Picker.Set(Picker.Foot, f"Loading ghosts... {Left} to go", GvGrey());
        else
            Picker.Set(Picker.Foot, f"{N} ghosts.   Mouse wheel scrolls.   Kept ghosts: Saved/GhostView/{Map}", GvGrey());
    }

    FString NoteOf(FString Key)
    {
        if (Opt == nullptr)
            return "";
        int i = Opt.NoteKeys.FindIndex(Key);
        return i >= 0 && i < Opt.NoteTexts.Num() ? Opt.NoteTexts[i] : "";
    }

    FString NoteKey;
    FString Typed;
    bool bTyping = false;
    TArray<FKey> TypeKeys;
    TArray<FString> TypeChars;

    void MakeTypeKeys()
    {
        TypeKeys.Add(EKeys::A); TypeChars.Add("a");
        TypeKeys.Add(EKeys::B); TypeChars.Add("b");
        TypeKeys.Add(EKeys::C); TypeChars.Add("c");
        TypeKeys.Add(EKeys::D); TypeChars.Add("d");
        TypeKeys.Add(EKeys::E); TypeChars.Add("e");
        TypeKeys.Add(EKeys::F); TypeChars.Add("f");
        TypeKeys.Add(EKeys::G); TypeChars.Add("g");
        TypeKeys.Add(EKeys::H); TypeChars.Add("h");
        TypeKeys.Add(EKeys::I); TypeChars.Add("i");
        TypeKeys.Add(EKeys::J); TypeChars.Add("j");
        TypeKeys.Add(EKeys::K); TypeChars.Add("k");
        TypeKeys.Add(EKeys::L); TypeChars.Add("l");
        TypeKeys.Add(EKeys::M); TypeChars.Add("m");
        TypeKeys.Add(EKeys::N); TypeChars.Add("n");
        TypeKeys.Add(EKeys::O); TypeChars.Add("o");
        TypeKeys.Add(EKeys::P); TypeChars.Add("p");
        TypeKeys.Add(EKeys::Q); TypeChars.Add("q");
        TypeKeys.Add(EKeys::R); TypeChars.Add("r");
        TypeKeys.Add(EKeys::S); TypeChars.Add("s");
        TypeKeys.Add(EKeys::T); TypeChars.Add("t");
        TypeKeys.Add(EKeys::U); TypeChars.Add("u");
        TypeKeys.Add(EKeys::V); TypeChars.Add("v");
        TypeKeys.Add(EKeys::W); TypeChars.Add("w");
        TypeKeys.Add(EKeys::X); TypeChars.Add("x");
        TypeKeys.Add(EKeys::Y); TypeChars.Add("y");
        TypeKeys.Add(EKeys::Z); TypeChars.Add("z");
        TypeKeys.Add(EKeys::Zero); TypeChars.Add("0");
        TypeKeys.Add(EKeys::One); TypeChars.Add("1");
        TypeKeys.Add(EKeys::Two); TypeChars.Add("2");
        TypeKeys.Add(EKeys::Three); TypeChars.Add("3");
        TypeKeys.Add(EKeys::Four); TypeChars.Add("4");
        TypeKeys.Add(EKeys::Five); TypeChars.Add("5");
        TypeKeys.Add(EKeys::Six); TypeChars.Add("6");
        TypeKeys.Add(EKeys::Seven); TypeChars.Add("7");
        TypeKeys.Add(EKeys::Eight); TypeChars.Add("8");
        TypeKeys.Add(EKeys::Nine); TypeChars.Add("9");
        TypeKeys.Add(EKeys::SpaceBar); TypeChars.Add(" ");
        TypeKeys.Add(EKeys::Hyphen); TypeChars.Add("-");
        TypeKeys.Add(EKeys::Period); TypeChars.Add(".");
    }

    UFUNCTION()
    void OnNoteClick()
    {
        DisarmDel();
        bTyping = true;
    }

    // While typing: letters, digits, space, - and . ; Shift for capitals; Backspace; Enter or Esc to finish.
    // Returns true when a key was used (so Esc does not also close the list).
    bool TypeTick(APlayerController PC)
    {
        if (!bTyping)
            return false;
        if (TypeKeys.Num() == 0)
            MakeTypeKeys();
        if (PC.WasInputKeyJustPressed(EKeys::Enter) || PC.WasInputKeyJustPressed(EKeys::Escape))
        {
            bTyping = false;
            FlushOpt(true);
            return true;
        }
        if (PC.WasInputKeyJustPressed(EKeys::BackSpace) && Typed.Len() > 0)
            Typed = Typed.LeftChop(1);
        bool bShift = PC.IsInputKeyDown(EKeys::LeftShift) || PC.IsInputKeyDown(EKeys::RightShift);
        for (int k = 0; k < TypeKeys.Num(); k++)
        {
            if (PC.WasInputKeyJustPressed(TypeKeys[k]) && Typed.Len() < 40)
                Typed += bShift ? TypeChars[k].ToUpper() : TypeChars[k];
        }
        return true;
    }

    // Writes one note into the settings in memory; the disk save is deferred (see FlushOpt).
    void StoreNote(FString Key, FString Text)
    {
        int i = Opt.NoteKeys.FindIndex(Key);
        if (i >= 0)
        {
            Opt.NoteKeys.RemoveAt(i);
            if (i < Opt.NoteTexts.Num())
                Opt.NoteTexts.RemoveAt(i);
        }
        if (Text.Len() > 0)
        {
            Opt.NoteKeys.Add(Key);
            Opt.NoteTexts.Add(Text);
        }
        bOptDirty = true;
        NoteDirtyAt = Gameplay::GetRealTimeSeconds();
    }

    // Saves at most once per typing burst: after 1 s idle, or at once when the note is finished or the list closes.
    void FlushOpt(bool bForce)
    {
        if (!bOptDirty)
            return;
        if (!bForce && Gameplay::GetRealTimeSeconds() - NoteDirtyAt < 1.0)
            return;
        SaveOpt();
    }

    // The note area sits at the right of the picked row while exactly one ghost is picked.
    void RefreshNote(int PickA, int PickB)
    {
        UCanvasPanel Cv = Picker.NoteCv;
        // The note belongs to the picked ghost you clicked last (or the only one picked).
        int A = PickA;
        if (LastPick.Len() > 0 && (LastPick == PathA || LastPick == PathB))
            A = IndexOf(LastPick);
        int Row = A - Top;
        bool bShow = !bOptionsOpen && A >= 0 && Row >= 0 && Row < GV_ROWS;
        Cv.SetVisibility(bShow ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
        if (!bShow)
        {
            // The row is only scrolled out of view (or the settings are open): keep the note
            // being typed and save the buffer instead of dropping it.
            if (NoteKey.Len() > 0 && Typed != NoteOf(NoteKey))
                StoreNote(NoteKey, Typed);
            if (A < 0 || bOptionsOpen)
            {
                NoteKey = "";
                bTyping = false;
            }
            return;
        }
        Cast<UCanvasPanelSlot>(Cv.Slot).SetPosition(FVector2D(GV_W - 16 - 312, GV_ROW_Y + Row * GV_ROW_H - 3));
        FString Key = Ghosts[A].Key;
        if (Key != NoteKey)
        {
            NoteKey = Key;
            Typed = NoteOf(Key);
            bTyping = false;
        }
        if (Typed != NoteOf(Key))
            StoreNote(Key, Typed);
        if (Typed.Len() == 0 && !bTyping)
            Picker.Set(Picker.NoteTx, "new route", FLinearColor(1, 1, 1, 0.25));
        else
            Picker.Set(Picker.NoteTx, bTyping ? Typed + "|" : Typed, GvWhite());
        Picker.NoteBg.SetColorAndOpacity(FLinearColor(1, 1, 1, bTyping ? 0.16 : 0.08));
    }

    FString LastPick;

    void DisarmDel()
    {
        DelArmPath = "";
        DelArmUntil = -1;
    }

    // First click on a kept row's delete button arms it ("sure?" for 3 s); the second click deletes the ghost.
    void DelRow(int i)
    {
        if (bOptionsOpen)
        {
            DisarmDel();
            return;
        }
        int k = Top + i;
        if (k < 0 || k >= Ghosts.Num())
            return;
        if (Ghosts[k].Kind != 0)
            return;
        FString P = Ghosts[k].Path;
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (DelArmPath != P || Now > DelArmUntil)
        {
            DelArmPath = P;
            DelArmUntil = Now + 3.0;
            RefreshPicker();
            return;
        }
        DelArmPath = "";
        DelArmUntil = -1;
        DeleteKept(k);
    }

    // Delete one kept ghost file (only inside GhostView's keep folder for this map) and forget it everywhere.
    void DeleteKept(int k)
    {
        if (k < 0 || k >= Ghosts.Num())
            return;
        if (Ghosts[k].Kind != 0)
            return;
        FString P = Ghosts[k].Path;
        FString Key = Ghosts[k].Key;
        FString Dir = KeptDir();
        if (Dir.Len() == 0)
            return;
        // The game lists paths with mixed / and \\: compare both with forward slashes only.
        FString Root = Dir.Replace("\\", "/") + "/";
        FString PSlash = P.Replace("\\", "/");
        FString Rel = PSlash.Replace(Root, "");
        if (Rel.Len() == 0 || Rel == PSlash || PSlash != Root + Rel || Rel.Contains(".."))
            return;
        GhostReplayFile::DeleteFileIfExists(P);
        GhostReplayFile::DeleteFileIfExists(P + ".gz");
        GhostReplayFile::DeleteFileIfExists(P + ".json.gz");
        Ghosts.RemoveAt(k);
        Top = Math::Clamp(Top, 0, Math::Max(0, Ghosts.Num() - GV_ROWS));
        for (int q = QFiles.Num() - 1; q >= 0; q--)
        {
            if (QFiles[q] == P)
            {
                QFiles.RemoveAt(q);
                if (q < QKinds.Num())
                    QKinds.RemoveAt(q);
            }
        }
        int Ki = KeptKeys.FindIndex(Key);
        if (Ki >= 0)
            KeptKeys.RemoveAt(Ki);
        if (Opt != nullptr)
        {
            int Si = Opt.SeenKeys.FindIndex(Key);
            if (Si >= 0)
            {
                Opt.SeenKeys.RemoveAt(Si);
                SaveOpt();
            }
        }
        if (PathA == P)
        {
            PathA = PathB;
            PathB = "";
        }
        else if (PathB == P)
            PathB = "";
        if (LastPick == P)
        {
            LastPick = PathA;
            if (LastPick.Len() == 0)
                LastPick = PathB;
        }
        if (NoteKey == Key)
        {
            NoteKey = "";
            Typed = "";
            bTyping = false;
        }
        CalNote = "";
        MuGhostIndexForget(P);
        MuGhostIndexFlush();
        Say("Ghost deleted");
    }

    void PickRow(int i)
    {
        DisarmDel();
        int k = Top + i;
        if (bOptionsOpen || k >= Ghosts.Num())
            return;
        FString P = Ghosts[k].Path;
        if (P != PathA && P != PathB)
            LastPick = P;
        else
            LastPick = P == PathA ? PathB : PathA;     // unpicking: the note moves to the other pick
        if (P == PathA)
        {
            PathA = PathB;
            PathB = "";
        }
        else if (P == PathB)
            PathB = "";
        else if (PathA.Len() == 0)
            PathA = P;
        else
            PathB = P;
        CalNote = "";
        RefreshPicker();
    }

    UFUNCTION() void OnRow0() { PickRow(0); }
    UFUNCTION() void OnRow1() { PickRow(1); }
    UFUNCTION() void OnRow2() { PickRow(2); }
    UFUNCTION() void OnRow3() { PickRow(3); }
    UFUNCTION() void OnRow4() { PickRow(4); }
    UFUNCTION() void OnRow5() { PickRow(5); }
    UFUNCTION() void OnRow6() { PickRow(6); }
    UFUNCTION() void OnRow7() { PickRow(7); }
    UFUNCTION() void OnRow8() { PickRow(8); }
    UFUNCTION() void OnRow9() { PickRow(9); }
    UFUNCTION() void OnRow10() { PickRow(10); }
    UFUNCTION() void OnRow11() { PickRow(11); }
    UFUNCTION() void OnRow12() { PickRow(12); }
    UFUNCTION() void OnRow13() { PickRow(13); }
    UFUNCTION() void OnDel0() { DelRow(0); }
    UFUNCTION() void OnDel1() { DelRow(1); }
    UFUNCTION() void OnDel2() { DelRow(2); }
    UFUNCTION() void OnDel3() { DelRow(3); }
    UFUNCTION() void OnDel4() { DelRow(4); }
    UFUNCTION() void OnDel5() { DelRow(5); }
    UFUNCTION() void OnDel6() { DelRow(6); }
    UFUNCTION() void OnDel7() { DelRow(7); }
    UFUNCTION() void OnDel8() { DelRow(8); }
    UFUNCTION() void OnDel9() { DelRow(9); }
    UFUNCTION() void OnDel10() { DelRow(10); }
    UFUNCTION() void OnDel11() { DelRow(11); }
    UFUNCTION() void OnDel12() { DelRow(12); }
    UFUNCTION() void OnDel13() { DelRow(13); }

    UFUNCTION() void OnBtn0()
    {
        DisarmDel();
        if (bOptionsOpen)
            return;
        if (bWatching)
        {
            // Watch pressed over a running watch: stop it and start the picked ones.
            CloseWatchMenu();
            StopWatch(false);
        }
        StartWatch();
    }
    UFUNCTION() void OnBtn1()
    {
        DisarmDel();
        if (bOptionsOpen)
            return;
        bLive = !bLive;
        CalNote = "";
        if (bLive && bWatching)
        {
            // Do not reload the picked ghosts into the running watch: compare the ghosts on screen.
            if (bTwo)
                Calibrate();
        }
        else if (bLive && IndexOf(PathA) >= 0 && IndexOf(PathB) >= 0 && LoadData(PathA, DataA) && LoadData(PathB, DataB))
            Calibrate();
        RefreshPicker();
    }
    UFUNCTION() void OnBtn2()
    {
        DisarmDel();
        if (bOptionsOpen)
            return;
        Opt.bCinematic = !Opt.bCinematic;
        SaveOpt();
        RefreshPicker();
    }
    UFUNCTION() void OnBtn3() { DisarmDel(); SetOptions(!bOptionsOpen); }
    UFUNCTION() void OnBtn4()
    {
        DisarmDel();
        if (bOptionsOpen)
            return;
        if (bWatchMenu)
            CloseWatchMenu();
        else
            SetPicker(false);
    }

    // ------------------------------------------------------------------ compare (shared checkpoints)
    // Candidate points are spread evenly along ghost 1's path. A candidate becomes a checkpoint when ghost 2
    // passes near it too (searched in order, so loops and crossings don't jump). The radius starts small and
    // grows until at least 5 match (different routes still share some places). At each checkpoint the
    // difference is ghost 2's time there minus ghost 1's: the split shown on both sides.
    TArray<float64> CpA;
    TArray<float64> CpB;
    FString CalNote;
    bool bLive = false;

    // 8 checkpoints (start and finish come on top). 24 candidates are spread evenly along ghost 1's path; one
    // matches when ghost 2 passes within the radius (searched in order, so loops and crossings don't jump).
    // The checkpoint itself is the centre between the two passes, and each run's time is taken where it is
    // closest to that centre. The radius grows (3 m steps, up to 18 m) until 8 match; then 8 are picked
    // evenly from the matches.
    void Calibrate()
    {
        int NA = DataA.Frames.Num();
        int NB = DataB.Frames.Num();
        TArray<float64> Dist;
        Dist.Add(0);
        for (int i = 1; i < NA; i++)
            Dist.Add(Dist[i - 1] + (DataA.Frames[i].Location - DataA.Frames[i - 1].Location).Size());
        float64 Total = Dist[NA - 1];
        TArray<int> Cand;
        int i0 = 0;
        for (int k = 1; k <= 24; k++)
        {
            float64 At = Total * k / 25.0;
            while (i0 < NA - 1 && Dist[i0] < At)
                i0++;
            Cand.Add(i0);
        }
        TArray<float64> MA;
        TArray<float64> MB;
        float64 Radius = 300;      // cm
        for (int Try = 0; Try < 6; Try++)
        {
            MA.Empty();
            MB.Empty();
            int a0 = 0;
            int b0 = 0;
            for (int k = 0; k < Cand.Num(); k++)
            {
                FVector P = DataA.Frames[Cand[k]].Location;
                int Jb = Nearest(DataB, P, b0, Radius);
                if (Jb < 0)
                    continue;
                FVector C = (P + DataB.Frames[Jb].Location) * 0.5;
                int Ia = Nearest(DataA, C, a0, 1e9);
                int Ib = Nearest(DataB, C, b0, 1e9);
                a0 = Ia;
                b0 = Ib;
                MA.Add(DataA.Frames[Ia].TimeSeconds);
                MB.Add(DataB.Frames[Ib].TimeSeconds);
            }
            if (MA.Num() >= 8)
                break;
            Radius += 300;
        }
        CpA.Empty();
        CpB.Empty();
        int N = MA.Num();
        int Keep = Math::Min(8, N);
        for (int k = 0; k < Keep; k++)
        {
            int Idx = Keep == N ? k : Math::RoundToInt((k + 0.5) * N / Keep - 0.5);
            CpA.Add(MA[Idx]);
            CpB.Add(MB[Idx]);
        }
        int M = Math::RoundToInt(Radius / 100.0);
        if (Keep == 0)
            CalNote = "These two routes share no places - only the final times are compared.";
        else
            CalNote = f"{Keep} shared checkpoints found (within {M} m), plus start and finish.";
        MapA = BuildMap(DataA, DataB);
        MapB = BuildMap(DataB, DataA);
    }

    // Live delta. For every frame of Src: the time Dst passed that same spot (projected onto Dst's path between
    // two frames, so finer than the 0.05 s recording), or -1 where Dst was more than 6 m away (different route).
    // Searched forward only, a few seconds at a time, so loops and crossings don't jump.
    TArray<float64> MapA;
    TArray<float64> MapB;

    TArray<float64> BuildMap(FGhostReplayData& Src, FGhostReplayData& Dst)
    {
        TArray<float64> Out;
        int ND = Dst.Frames.Num();
        int j0 = 0;
        for (int i = 0; i < Src.Frames.Num(); i++)
        {
            FVector P = Src.Frames[i].Location;
            int Best = -1;
            float64 BestD = 600.0 * 600.0;
            int Last = Math::Min(j0 + 200, ND - 1);
            for (int j = j0; j <= Last; j++)
            {
                float64 Q = (Dst.Frames[j].Location - P).SizeSquared();
                if (Q < BestD)
                {
                    BestD = Q;
                    Best = j;
                }
            }
            if (Best < 0)
            {
                Out.Add(-1);
                continue;
            }
            j0 = Best;
            float64 T = Dst.Frames[Best].TimeSeconds;
            // Refine on the neighbouring segment the point projects onto.
            for (int s2 = -1; s2 <= 0; s2++)
            {
                int k = Best + s2;
                if (k < 0 || k + 1 >= ND)
                    continue;
                FVector A0 = Dst.Frames[k].Location;
                FVector Seg = Dst.Frames[k + 1].Location - A0;
                float64 L2 = Seg.SizeSquared();
                if (L2 < 1)
                    continue;
                float64 U = (P - A0).DotProduct(Seg) / L2;
                if (U >= 0 && U <= 1)
                {
                    T = Dst.Frames[k].TimeSeconds + (Dst.Frames[k + 1].TimeSeconds - Dst.Frames[k].TimeSeconds) * U;
                    break;
                }
            }
            Out.Add(T);
        }
        return Out;
    }

    // Seconds ghost 2 is behind ghost 1 (negative = ahead), seen from one side: where that ghost is on its own
    // clock, when did the other one pass the same spot. Where the routes differ it keeps the last value.
    float64 DeltaFor(bool bSideA)
    {
        if (ClockA >= LenA && ClockB >= LenB)
            return LenB - LenA;
        if (bSideA)
        {
            float64 T = Math::Min(ClockA, LenA);
            float64 M = MapAt(MapA, DataA, T);
            if (M >= 0)
                LastA = M - T;
            return LastA;
        }
        float64 T2 = Math::Min(ClockB, LenB);
        float64 M2 = MapAt(MapB, DataB, T2);
        if (M2 >= 0)
            LastB = T2 - M2;
        return LastB;
    }

    // Map value at time T, interpolated between frames; -1 if either side is off-route.
    float64 MapAt(TArray<float64>& Map, FGhostReplayData& D, float64 T)
    {
        int N = Math::Min(Map.Num(), D.Frames.Num());
        if (N < 2)
            return -1;
        int i = 0;
        int Lo = 0;
        int Hi = N - 1;
        while (Hi - Lo > 1)
        {
            i = Lo + Math::FloorToInt((Hi - Lo) * 0.5);
            if (D.Frames[i].TimeSeconds <= T)
                Lo = i;
            else
                Hi = i;
        }
        float64 M0 = Map[Lo];
        float64 M1 = Map[Hi];
        if (M0 < 0 || M1 < 0)
            return -1;
        float64 Span = D.Frames[Hi].TimeSeconds - D.Frames[Lo].TimeSeconds;
        float64 U = Span > 0 ? Math::Clamp((T - D.Frames[Lo].TimeSeconds) / Span, 0.0, 1.0) : 0.0;
        return M0 + (M1 - M0) * U;
    }

    // Frame of D nearest to P from frame From on, within Radius (cm); -1 if none.
    int Nearest(FGhostReplayData& D, FVector P, int From, float64 Radius)
    {
        int Best = -1;
        float64 BestD = Radius * Radius;
        for (int j = From; j < D.Frames.Num(); j++)
        {
            float64 Q = (D.Frames[j].Location - P).SizeSquared();
            if (Q < BestD)
            {
                BestD = Q;
                Best = j;
            }
        }
        return Best;
    }

    // Split at the last checkpoint both ghosts have passed: seconds ghost 2 is behind (negative = ahead).
    // Returns false before the first one.
    bool LiveSplit(float64& D, int& K)
    {
        K = 0;
        if (ClockA >= LenA && ClockB >= LenB)
        {
            D = LenB - LenA;
            K = CpA.Num() + 1;
            return true;
        }
        for (int k = 0; k < CpA.Num(); k++)
        {
            if (ClockA >= CpA[k] && ClockB >= CpB[k])
            {
                D = CpB[k] - CpA[k];
                K = k + 1;
            }
        }
        return K > 0;
    }

    FString Signed(float64 D)
    {
        int Ms = Math::RoundToInt(Math::Abs(D) * 1000);
        int S = Math::FloorToInt(Ms / 1000.0);
        int R = Ms - S * 1000;
        FString RR = R < 10 ? f"00{R}" : (R < 100 ? f"0{R}" : f"{R}");
        FString Sg = D >= 0 ? "+" : "-";
        return f"{Sg}{S}.{RR}";
    }

    // ------------------------------------------------------------------ settings window

    void SetOptions(bool bOpen)
    {
        if (bOpen && Options == nullptr)
        {
            Options = Cast<UGvOptions>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UGvOptions::StaticClass()), Gameplay::GetPlayerController(0)));
            Options.Build(this);
            Options.AddToViewport(450);
        }
        bOptionsOpen = bOpen;
        if (Options != nullptr)
        {
            Options.SetVisibility(bOpen ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
            if (!bOpen && Options.Drop != nullptr)
                Options.Drop.SetVisibility(ESlateVisibility::Collapsed);
        }
        if (!bOpen && MoveWho == 2)
            CancelMove();
        if (bOpen)
            RefreshOptions();
    }

    FString OptText(int i)
    {
        int F = Opt.Fov;
        if (i == 0) return Opt.bFill ? "Picture:  fill the screen (cropped)" : "Picture:  whole view (like the game)";
        if (i == 1) return f"Field of view:  {F}";
        if (i == 2) return Opt.bSwap ? "Sides:  first ghost on the right" : "Sides:  first ghost on the left";
        if (i == 3) return Opt.bNoLabels ? "Names and times:  hidden" : "Names and times:  shown";
        if (i == 4) return Opt.bShowCp ? "Compare checkpoints:  shown" : "Compare checkpoints:  hidden (live difference only)";
        if (i == 5) return Opt.bCinematic ? "Cinematic:  on (just the picture; timeline when paused)" : "Cinematic:  off";
        if (i == 6) return Opt.bStay ? "After watching:  stay where you are" : "After watching:  go back to the start";
        if (i == 7) return Opt.bFeel ? "Camera movement:  on (lean, wider view at speed, landing dip, slide eye)" : "Camera movement:  off (steady camera)";
        if (i == GV_THEME_LINE) return "Theme:  " + GvThemeName(Opt.Theme) + "   v";
        return "Reset all settings to default";
    }

    // Hundredths as text: 95 -> "0.95", -25 -> "-0.25".
    FString Hund(int V)
    {
        int A = Math::Abs(V);
        int W = Math::FloorToInt(A / 100.0);
        int F = A - W * 100;
        FString Fs = F < 10 ? f"0{F}" : f"{F}";
        return V < 0 ? f"-{W}.{Fs}" : f"{W}.{Fs}";
    }

    int LookMin(int S) { return -8 + (S == 0 ? 0 : -2); }
    int LookMax(int S) { return S == 0 ? 4 : 10; }

    int LookValue(int S)
    {
        if (S == 0) return Opt.LookBright;
        if (S == 1) return Opt.LookGamma;
        if (S == 2) return Opt.LookContrast;
        return Opt.LookColour;
    }

    void RefreshLook()
    {
        TArray<FString> Names;
        Names.Add("Brightness (stops)");
        Names.Add("Gamma");
        Names.Add("Contrast");
        Names.Add("Colour");
        for (int s = 0; s < 4; s++)
        {
            int K = LookValue(s);
            int Lo = LookMin(s);
            int Hi = LookMax(s);
            FString Vtxt = s == 0 ? Hund(K * 25) : Hund(100 + K * 5);
            Options.Set(Options.SlLabel[s], Names[s], GvWhite());
            Options.Set(Options.SlValue[s], Vtxt, K == GvLookDef(s) ? GvGrey() : GvGreen());
            UCanvasPanelSlot MS = Cast<UCanvasPanelSlot>(Options.SlMark[s].Slot);
            float F = (K - Lo) * 1.0 / (Hi - Lo);
            MS.SetPosition(FVector2D(290 + F * 154, MS.GetPosition().Y));
        }
    }

    // One picture setting on both cameras.
    void ApplyLook(AGvCam C)
    {
        if (C == nullptr)
            return;
        float64 G = 1.0 + Opt.LookGamma * 0.05;
        float64 Ct = 1.0 + Opt.LookContrast * 0.05;
        float64 Sa = 1.0 + Opt.LookColour * 0.05;
        C.Cap.PostProcessSettings.bOverride_AutoExposureBias = true;
        C.Cap.PostProcessSettings.AutoExposureBias = Opt.LookBright * 0.25;
        C.Cap.PostProcessSettings.bOverride_ColorGamma = true;
        C.Cap.PostProcessSettings.ColorGamma = FVector4(G, G, G, 1.0);
        C.Cap.PostProcessSettings.bOverride_ColorContrast = true;
        C.Cap.PostProcessSettings.ColorContrast = FVector4(Ct, Ct, Ct, 1.0);
        C.Cap.PostProcessSettings.bOverride_ColorSaturation = true;
        C.Cap.PostProcessSettings.ColorSaturation = FVector4(Sa, Sa, Sa, 1.0);
    }

    void ChangeLook(int S, int Dir)
    {
        DisarmDel();
        int V = Math::Clamp(LookValue(S) + Dir, LookMin(S), LookMax(S));
        if (S == 0) Opt.LookBright = V;
        else if (S == 1) Opt.LookGamma = V;
        else if (S == 2) Opt.LookContrast = V;
        else Opt.LookColour = V;
        SaveOpt();
        ApplyLook(CamL);
        ApplyLook(CamR);
        // The game is paused behind the list, so the cameras do not draw by themselves: draw once now.
        if (CamL != nullptr)
            CamL.Cap.CaptureScene();
        if (CamR != nullptr)
            CamR.Cap.CaptureScene();
        RefreshOptions();
    }

    UFUNCTION() void OnLookReset()
    {
        DisarmDel();
        Opt.LookBright = GvLookDef(0);
        Opt.LookGamma = GvLookDef(1);
        Opt.LookContrast = GvLookDef(2);
        Opt.LookColour = GvLookDef(3);
        SaveOpt();
        ApplyLook(CamL);
        ApplyLook(CamR);
        if (CamL != nullptr)
            CamL.Cap.CaptureScene();
        if (CamR != nullptr)
            CamR.Cap.CaptureScene();
        RefreshOptions();
    }

    UFUNCTION() void OnSlDn0() { ChangeLook(0, -1); }
    UFUNCTION() void OnSlUp0() { ChangeLook(0, 1); }
    UFUNCTION() void OnSlDn1() { ChangeLook(1, -1); }
    UFUNCTION() void OnSlUp1() { ChangeLook(1, 1); }
    UFUNCTION() void OnSlDn2() { ChangeLook(2, -1); }
    UFUNCTION() void OnSlUp2() { ChangeLook(2, 1); }
    UFUNCTION() void OnSlDn3() { ChangeLook(3, -1); }
    UFUNCTION() void OnSlUp3() { ChangeLook(3, 1); }

    void RefreshOptions()
    {
        RefreshLook();
        for (int i = 0; i < GV_OPTS; i++)
        {
            Options.Set(Options.Lines[i], OptText(i), GvWhite());
            Options.LineBg[i].SetColorAndOpacity(FLinearColor(1, 1, 1, Options.LineHit[i].IsHovered() ? 0.07 : 0));
        }
        Options.Set(Options.Lines[GV_OPTS - 1], OptText(GV_OPTS - 1), GvGrey());
        for (int t = 0; t < GV_THEMES; t++)
        {
            bool bOn = t == Opt.Theme;
            Options.Set(Options.DropTx[t], GvThemeName(t), bOn ? GvGreen() : GvWhite());
            Options.DropBg[t].SetColorAndOpacity(FLinearColor(1, 1, 1, bOn ? 0.06 : (Options.DropHit[t].IsHovered() ? 0.08 : 0)));
        }
    }

    void ChangeOpt(int i)
    {
        DisarmDel();
        if (i == 0) Opt.bFill = !Opt.bFill;
        if (i == 1) Opt.Fov = Opt.Fov >= 140 ? 80 : Opt.Fov + 10;
        if (i == 2) Opt.bSwap = !Opt.bSwap;
        if (i == 3) Opt.bNoLabels = !Opt.bNoLabels;
        if (i == 4) Opt.bShowCp = !Opt.bShowCp;
        if (i == 5) Opt.bCinematic = !Opt.bCinematic;
        if (i == 6) Opt.bStay = !Opt.bStay;
        if (i == 7) Opt.bFeel = !Opt.bFeel;
        if (i == GV_THEME_LINE)
        {
            bool bShow = Options.Drop.GetVisibility() == ESlateVisibility::Collapsed;
            Options.Drop.SetVisibility(bShow ? ESlateVisibility::SelfHitTestInvisible : ESlateVisibility::Collapsed);
            RefreshOptions();
            return;
        }
        if (i == GV_OPTS - 1)
        {
            // Reset the settings, keep your notes.
            TArray<FString> KeepK = Opt.NoteKeys;
            TArray<FString> KeepT = Opt.NoteTexts;
            Opt = Cast<UGvSave>(Gameplay::CreateSaveGameObject(UGvSave::StaticClass()));
            Opt.NoteKeys = KeepK;
            Opt.NoteTexts = KeepT;
            SaveOpt();
            ApplyLook(CamL);
            ApplyLook(CamR);
            bOffInit = false;
            SortGhosts();
            Rebuild();
            return;
        }
        SaveOpt();
        RefreshOptions();
    }

    UFUNCTION() void OnOpt0() { ChangeOpt(0); }
    UFUNCTION() void OnOpt1() { ChangeOpt(1); }
    UFUNCTION() void OnOpt2() { ChangeOpt(2); }
    UFUNCTION() void OnOpt3() { ChangeOpt(3); }
    UFUNCTION() void OnOpt4() { ChangeOpt(4); }
    UFUNCTION() void OnOpt5() { ChangeOpt(5); }
    UFUNCTION() void OnOpt6() { ChangeOpt(6); }
    UFUNCTION() void OnOpt7() { ChangeOpt(7); }
    UFUNCTION() void OnOpt8() { ChangeOpt(8); }
    UFUNCTION() void OnOpt9() { ChangeOpt(9); }
    UFUNCTION() void OnTheme0() { SetTheme(0); }
    UFUNCTION() void OnTheme1() { SetTheme(1); }
    UFUNCTION() void OnTheme2() { SetTheme(2); }
    UFUNCTION() void OnTheme3() { SetTheme(3); }
    UFUNCTION() void OnTheme4() { SetTheme(4); }
    UFUNCTION() void OnTheme5() { SetTheme(5); }
    UFUNCTION() void OnTheme6() { SetTheme(6); }
    UFUNCTION() void OnTheme7() { SetTheme(7); }
    UFUNCTION() void OnTheme8() { SetTheme(8); }
    UFUNCTION() void OnTheme9() { SetTheme(9); }

    void SetTheme(int T)
    {
        DisarmDel();
        Opt.Theme = T;
        SaveOpt();
        Rebuild();
    }

    // Colours are set when the windows are built: rebuild our two windows (only our own widgets).
    void Rebuild()
    {
        if (Options != nullptr)
            Options.RemoveFromParent();
        Options = nullptr;
        if (Picker != nullptr)
            Picker.RemoveFromParent();
        Picker = nullptr;
        SetPicker(true);
        SetOptions(true);
    }
    UFUNCTION() void OnOptClose() { DisarmDel(); SetOptions(false); }

    // ------------------------------------------------------------------ watching

    bool LoadData(FString Path, FGhostReplayData& Out)
    {
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        FString R = "";
        FString E = "";
        Out.Frames.Empty();
        return GS != nullptr && GS.LoadReplayFromFile(Path, Out, R, E) && Out.Frames.Num() >= 2;
    }

    // Render target height for a two-ghost half, from the box aspect (so fill does not stretch the picture).
    int TwoH(int W)
    {
        int VX = 0;
        int VY = 0;
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC != nullptr)
            PC.GetViewportSize(VX, VY);
        float64 Frac = Opt.bFill ? 0.8 : 0.5;
        if (VX > 0 && VY > 0)
        {
            float64 Hf = float64(W) * Frac * float64(VY) / (0.5 * float64(VX));
            return Math::Clamp(Math::RoundToInt(Hf), 16, 4096);
        }
        return Opt.bFill ? 864 : 540;
    }

    void StartWatch()
    {
        bSlotUsed = false;      // starting a watch closes the list: that must not empty the slot again
        NextGhostScan = 0;      // scan on the first POV frame, then once a second
        int A = IndexOf(PathA);
        int B = IndexOf(PathB);
        if (A < 0)
        {
            Say("Pick a ghost first.");
            return;
        }
        bTwo = B >= 0;
        if (!LoadData(PathA, DataA) || (bTwo && !LoadData(PathB, DataB)))
        {
            Say("Could not read that ghost file.");
            return;
        }
        if (bTwo && bLive)
            Calibrate();
        LenA = DataA.Frames[DataA.Frames.Num() - 1].TimeSeconds;
        LenB = bTwo ? DataB.Frames[DataB.Frames.Num() - 1].TimeSeconds : 0.0;
        ExactA = Ghosts[A].Time;
        ExactB = bTwo ? Ghosts[B].Time : 0.0;
        NameA = Ghosts[A].Who + "   " + TimeText(Ghosts[A].Time);
        NameB = bTwo ? Ghosts[B].Who + "   " + TimeText(Ghosts[B].Time) : "";
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        FString Lead = (bTwo && LenB > LenA) ? PathB : PathA;
        // The game does not always load a ghost straight from its own save folders: give it a copy written
        // like a kept ghost (those always load), in a folder the list never shows.
        FString Copy = WatchCopy((bTwo && LenB > LenA) ? DataB : DataA);
        if (Copy.Len() > 0)
            Lead = Copy;
        WatchLead = Lead;
        Retries = 0;
        if (GS == nullptr)
            return;
        // Empty the game's ghost slots first: a ghost already loaded there (e.g. one opened from the leaderboard)
        // can win the slot, and the viewer would then sit on that one with its clock not running.
        GS.ClearAllReplays();
        bLoaded = GS.ForceLoadGhostSlot(Lead, "", 0);   // refused right after clearing? retried in WatchTick
        SetPicker(false);
        HideKeep();
        // Whole view: each picture is 16:9 like the game's own view. Fill: each half is tall and cropped.
        int W = bTwo ? 960 : 1920;
        int H = bTwo ? TwoH(W) : 1080;
        if (!bTwo)
        {
            // One ghost: draw at the size of your screen (not a fixed 1080p) so the picture is as sharp as the game's own.
            int VX = 0;
            int VY = 0;
            Gameplay::GetPlayerController(0).GetViewportSize(VX, VY);
            if (VX >= 960 && VY >= 540)
            {
                W = Math::Min(VX, 3840);
                H = Math::Min(VY, 2160);
            }
        }
        UTextureRenderTarget2D RL = Rendering::CreateRenderTarget2D(W, H);
        UTextureRenderTarget2D RR = bTwo ? Rendering::CreateRenderTarget2D(W, H) : RL;
        RT_L = RL;
        RT_R = RR;
        CamL = MakeCam(RL);
        CamR = bTwo ? MakeCam(RR) : nullptr;
        bMoving = false;
        AlphaTick = 0;
        bAlphaDone = Opt.bAlphaFix;
        BuildScreen();
        bPaused = false;
        Speed = 1;
        Clock = 0;
        OffA = 0;
        OffB = 0;
        ClockA = 0;
        ClockB = 0;
        LastA = 0;
        LastB = 0;
        BothDoneSince = -1;
        FrameA = 0;
        FrameB = 0;
        HopFlashA = -100;
        HopFlashB = -100;
        SeenFrameTA = -1;
        SeenFrameTB = -1;
        LastReal = Gameplay::GetRealTimeSeconds();
        WatchStart = LastReal;
        bPov = false;
        bRestarted = false;
        AtEndSince = -1;
        PrevClock = -1;
        LastMoveReal = LastReal;
        BarUntil = -1;
        ResetCine(CineL, LastReal, Opt.Fov);
        ResetCine(CineR, LastReal, Opt.Fov);
        AppliedFov = Opt.Fov;
        bWatching = true;
    }

    float64 WatchStart = 0;
    FString WatchLead;
    bool bLoaded = false;
    FString SayText;
    float64 SayUntil = -1;

    // A short message in the list's footer for a few seconds.
    void Say(FString T)
    {
        SayText = T;
        SayUntil = Gameplay::GetRealTimeSeconds() + 6;
        if (bPickerOpen)
            RefreshPicker();
    }
    int Retries = 0;
    float64 PovSince = 0;
    bool bMoving = false;
    int AlphaTick = 0;
    bool bAlphaDone = false;
    bool bRestarted = false;
    float64 NextPovTry = 0;
    float64 AtEndSince = -1;
    bool bPov = false;

    // The game's ghost bodies would stand in front of our cameras: hide them from both.
    // The scan walks every actor in the level, so it runs at most once a second, not every frame.
    float64 NextGhostScan = 0;
    void HideGhostBodies(float64 Now)
    {
        if (Now < NextGhostScan)
            return;
        NextGhostScan = Now + 1.0;
        TArray<AActor> Actors;
        GetAllActorsOfClass(AActor::StaticClass(), Actors);
        for (int i = 0; i < Actors.Num(); i++)
        {
            AActor X = Actors[i];
            if (X == nullptr || Cast<ANewParkourCharacter>(X) == nullptr || !X.GetClass().GetName().ToString().Contains("Ghost"))
                continue;
            if (CamL != nullptr && !CamL.Cap.HiddenActors.Contains(X))
                CamL.Cap.HiddenActors.Add(X);
            if (CamR != nullptr && !CamR.Cap.HiddenActors.Contains(X))
                CamR.Cap.HiddenActors.Add(X);
        }
    }

    UUserWidget FindGameplayUI()
    {
        TArray<UUserWidget> Widgets;
        Widget::GetAllWidgetsOfClass(Widgets, UUserWidget::StaticClass(), false);
        // Each level makes its own HUD; the previous level's copy can linger off-screen for a while.
        for (int i = 0; i < Widgets.Num(); i++)
        {
            UUserWidget W = Widgets[i];
            if (W != nullptr && W.IsInViewport() && W.GetClass().GetName().ToString().Contains("GameplayUI"))
                return W;
        }
        return nullptr;
    }

    UTextBlock HudText(TArray<UWidget> All, FString Want)
    {
        for (int i = 0; i < All.Num(); i++)
        {
            UTextBlock T = Cast<UTextBlock>(All[i]);
            if (T != nullptr && T.GetName().ToString() == Want)
                return T;
        }
        return nullptr;
    }

    UUserWidget FindInputViewer()
    {
        TArray<UUserWidget> Widgets;
        Widget::GetAllWidgetsOfClass(Widgets, UUserWidget::StaticClass(), false);
        UUserWidget Fallback = nullptr;
        for (int i = 0; i < Widgets.Num(); i++)
        {
            UUserWidget W = Widgets[i];
            if (W == nullptr || !W.IsInViewport() || !W.GetClass().GetName().ToString().Contains("InputViewer"))
                continue;
            ESlateVisibility Sv = W.GetVisibility();
            if (Sv != ESlateVisibility::Collapsed && Sv != ESlateVisibility::Hidden)
                return W;
            if (Fallback == nullptr)
                Fallback = W;
        }
        return Fallback;
    }

    // The five key texts of a native viewer (up, left, down, right, jump) and their resting colours.
    void CacheViewerKeys(UInputViewer V, TArray<UTextBlock>& Keys, TArray<FSlateColor>& Cols)
    {
        Keys.Empty();
        Cols.Empty();
        if (V == nullptr)
            return;
        TArray<UWidget> All;
        V.GetAllWidgets(All);
        TArray<FString> Names;
        Names.Add("TextBlock_0");   // up
        Names.Add("TextBlock");     // left
        Names.Add("TextBlock_2");   // down
        Names.Add("TextBlock_1");   // right
        Names.Add("TextBlock_4");   // jump
        TArray<UTextBlock> Found;
        TArray<FSlateColor> Columns;
        for (int i = 0; i < 5; i++)
        {
            UTextBlock T = HudText(All, Names[i]);
            if (T == nullptr)
                return;             // unknown tree: leave the key colours alone, the bools still drive the viewer
            Found.Add(T);
            Columns.Add(T.ColorAndOpacity);
        }
        Keys = Found;
        Cols = Columns;
    }

    // Drive one clone from a ghost's input mask. The viewer's own tick resets its bools every frame,
    // so our driver runs after it and also sets the key text colours directly.
    void DriveSide(UInputViewer V, TArray<UTextBlock>& Keys, TArray<FSlateColor>& Cols, int Mask)
    {
        if (V == nullptr)
            return;
        V.bMoveForward = (Mask & 1) != 0;
        V.bMoveBackward = (Mask & 2) != 0;
        V.bMoveRight = (Mask & 4) != 0;
        V.bMoveLeft = (Mask & 8) != 0;
        V.bCrouch = (Mask & 64) != 0;
        V.bJump = (Mask & 512) != 0;
        FLinearColor On = FLinearColor(1.0, 0.45, 0.05, 1.0);
        for (int i = 0; i < Keys.Num() && i < Cols.Num() && i < 5; i++)
        {
            UTextBlock T = Keys[i];
            if (T == nullptr)
                continue;
            bool bOn = false;
            if (i == 0) bOn = (Mask & 1) != 0;      // up = W
            if (i == 1) bOn = (Mask & 8) != 0;      // left = A
            if (i == 2) bOn = (Mask & 2) != 0;      // down = S
            if (i == 3) bOn = (Mask & 4) != 0;      // right = D
            if (i == 4) bOn = (Mask & 512) != 0;    // jump
            T.SetColorAndOpacity(bOn ? FSlateColor(On) : Cols[i]);
        }
    }

    void DriveInputs()
    {
        if (!bTwo || ViewL == nullptr || ViewR == nullptr)
            return;
        if (bViewGameHidden && IsValid(ViewGame) && ViewGame.GetVisibility() != ESlateVisibility::Collapsed)
            ViewGame.SetVisibility(ESlateVisibility::Collapsed);
        DriveSide(ViewL, KeysL, KeyColsL, LastKL);
        DriveSide(ViewR, KeysR, KeyColsR, LastKR);
    }

    // Two ghosts: make OUR two clones of the game's own viewer (once per watch) and hide the game's one.
    void MakeInputViewers()
    {
        if (ViewL != nullptr || ViewR != nullptr || Screen == nullptr)
            return;
        UUserWidget Inp = FindInputViewer();     // only before our clones exist: never scan by name again after
        if (Inp == nullptr)
            return;
        UInputViewer V = Cast<UInputViewer>(Inp);
        if (V == nullptr)
            return;
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        UInputViewer VL = Cast<UInputViewer>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(V.GetClass()), PC));
        UInputViewer VR = Cast<UInputViewer>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(V.GetClass()), PC));
        if (VL == nullptr || VR == nullptr)
            return;
        ViewGame = V;
        VisViewGame = V.GetVisibility();
        bViewGameHidden = true;
        V.SetVisibility(ESlateVisibility::Collapsed);
        ViewL = VL;
        ViewR = VR;
        ViewL.SetObservedCharacter(nullptr);
        ViewR.SetObservedCharacter(nullptr);
        Screen.AddInputViewer(ViewL, false);
        Screen.AddInputViewer(ViewR, true);
        CacheViewerKeys(ViewL, KeysL, KeyColsL);
        CacheViewerKeys(ViewR, KeysR, KeyColsR);
        InDrv = Cast<UGvInputDriver>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UGvInputDriver::StaticClass()), PC));
        if (InDrv != nullptr)
        {
            InDrv.Build();
            InDrv.AddToViewport(600);        // above the clones: its Tick runs after theirs
        }
        bool bShow = !Opt.bCinematic;
        bViewersShown = bShow;
        if (!bShow)
        {
            ViewL.SetVisibility(ESlateVisibility::Collapsed);
            ViewR.SetVisibility(ESlateVisibility::Collapsed);
        }
    }

    void KeepInputViewers(float64 Now)
    {
        if (ViewL == nullptr || ViewR == nullptr)
        {
            if (Now >= NextViewTry)
            {
                NextViewTry = Now + 0.5;
                MakeInputViewers();
            }
            return;
        }
        // Never find the game's viewer by class name again: keep the remembered one hidden.
        if (bViewGameHidden && IsValid(ViewGame) && ViewGame.GetVisibility() != ESlateVisibility::Collapsed)
            ViewGame.SetVisibility(ESlateVisibility::Collapsed);
        UNewVholumeGameInstance GI = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
        bool bShow = !Opt.bCinematic && GI != nullptr && GI.IsInputViewerVisible();
        if (bShow != bViewersShown)
        {
            bViewersShown = bShow;
            ESlateVisibility Sv = bShow ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed;
            if (IsValid(ViewL))
                ViewL.SetVisibility(Sv);
            if (IsValid(ViewR))
                ViewR.SetVisibility(Sv);
        }
    }

    // Remove our two clones and the driver, and put the game's own viewer back as it was.
    void StopInputViewers()
    {
        if (ViewL != nullptr)
        {
            ViewL.RemoveFromParent();
            ViewL = nullptr;
        }
        if (ViewR != nullptr)
        {
            ViewR.RemoveFromParent();
            ViewR = nullptr;
        }
        if (InDrv != nullptr)
        {
            InDrv.RemoveFromParent();
            InDrv = nullptr;
        }
        if (bViewGameHidden && IsValid(ViewGame))
            ViewGame.SetVisibility(VisViewGame);
        bViewGameHidden = false;
        ViewGame = nullptr;
        KeysL.Empty();
        KeyColsL.Empty();
        KeysR.Empty();
        KeyColsR.Empty();
        LastKL = 0;
        LastKR = 0;
        NextViewTry = 0;
        bViewersShown = false;
    }

    // Hide the game's own middle speedometer (the crosshair one, middle of the screen) while watching, and
    // remember its slot so our per-ghost speeds can sit in the same spot.
    void TweakHud()
    {
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (Now < NextHudTry)
            return;
        NextHudTry = Now + 0.5;
        UUserWidget Gui = FindGameplayUI();
        if (Gui == nullptr)
            return;
        TArray<UWidget> All;
        Gui.GetAllWidgets(All);
        // Two ghosts only: hide the big top-right timer, the top-right speedometer and "Watching <name>'s ghost".
        // Never collapse GhostPOV / GhostPOVInfos: that would hide the ESC line and the bottom clock+slider.
        if (bTwo)
        {
            UTextBlock Tm = HudText(All, "TimerText");
            if (Tm != nullptr)
            {
                if (!bHudTimerHidden)
                {
                    VisHudTimer = Tm.GetVisibility();
                    bHudTimerHidden = true;
                }
                Tm.SetVisibility(ESlateVisibility::Collapsed);
            }
            UTextBlock So = HudText(All, "SpeedometerText");
            if (So != nullptr)
            {
                if (!bHudSpeedoHidden)
                {
                    VisHudSpeedo = So.GetVisibility();
                    bHudSpeedoHidden = true;
                }
                So.SetVisibility(ESlateVisibility::Collapsed);
            }
            UTextBlock Wa = HudText(All, "TextBlock_70");
            if (Wa != nullptr)
            {
                if (!bHudWatchHidden)
                {
                    VisHudWatch = Wa.GetVisibility();
                    bHudWatchHidden = true;
                }
                Wa.SetVisibility(ESlateVisibility::Collapsed);
            }
        }
        UTextBlock Sp = HudText(All, "CrosshairSpeedometerText");
        if (Sp == nullptr)
            return;
        if (!bHudSpeedHidden)
        {
            VisHudSpeed = Sp.GetVisibility();
            bHudSpeedHidden = true;
        }
        UCanvasPanelSlot CS = Cast<UCanvasPanelSlot>(Sp.Slot);
        if (CS != nullptr)
        {
            HudSpeedAnchors = CS.GetAnchors();
            HudSpeedAlign = CS.GetAlignment();
            HudSpeedPos = CS.GetPosition();
            HudSpeedFont = Sp.Font;
            bHaveSpeedSlot = true;
        }
        Sp.SetVisibility(ESlateVisibility::Collapsed);
    }

    void RestoreHud()
    {
        if (!bHudSpeedHidden && !bHaveSpeedSlot && !bHudTimerHidden && !bHudSpeedoHidden && !bHudWatchHidden)
            return;
        UUserWidget Gui = FindGameplayUI();
        if (Gui != nullptr)
        {
            TArray<UWidget> All;
            Gui.GetAllWidgets(All);
            UTextBlock Sp = HudText(All, "CrosshairSpeedometerText");
            if (Sp != nullptr && bHudSpeedHidden)
                Sp.SetVisibility(VisHudSpeed);
            UTextBlock Tm = HudText(All, "TimerText");
            if (Tm != nullptr && bHudTimerHidden)
                Tm.SetVisibility(VisHudTimer);
            UTextBlock So = HudText(All, "SpeedometerText");
            if (So != nullptr && bHudSpeedoHidden)
                So.SetVisibility(VisHudSpeedo);
            UTextBlock Wa = HudText(All, "TextBlock_70");
            if (Wa != nullptr && bHudWatchHidden)
                Wa.SetVisibility(VisHudWatch);
        }
        bHudTimerHidden = false;
        bHudSpeedoHidden = false;
        bHudWatchHidden = false;
        bHudSpeedHidden = false;
        bHaveSpeedSlot = false;
        bSpeedSpotPlaced = false;
    }

    // One ghost: the native slot. Two ghosts: bottom centre of each picture, a small offset up.
    void PlaceSpeedSpots()
    {
        if (Screen == nullptr || !bHaveSpeedSlot || bSpeedSpotPlaced)
            return;
        for (int s = 0; s < 2; s++)
        {
            UTextBlock T = s == 0 ? Screen.SpeedL : Screen.SpeedR;
            if (T == nullptr)
                continue;
            UCanvasPanelSlot S = Cast<UCanvasPanelSlot>(T.Slot);
            if (S == nullptr)
                continue;
            if (bTwo)
            {
                FAnchors A;
                A.Minimum = FVector2D(s == 1 ? 0.75 : 0.25, Screen.PicBottom);
                A.Maximum = A.Minimum;
                S.SetAnchors(A);
                S.SetAlignment(FVector2D(0.5, 1.0));
                S.SetPosition(FVector2D(0, -10));
            }
            else
            {
                S.SetAnchors(HudSpeedAnchors);
                S.SetAlignment(HudSpeedAlign);
                S.SetPosition(HudSpeedPos);
            }
            T.SetFont(HudSpeedFont);
        }
        bSpeedSpotPlaced = true;
    }

    // Some setups return capture alpha 0 (the picture is then drawn transparent = a black screen). The fix is to
    // composite the camera output onto an opaque render target. Applied automatically once a black picture is detected.
    void ApplyAlphaFix(AGvCam C)
    {
        if (C == nullptr || !Opt.bAlphaFix)
            return;
        C.Cap.CompositeMode = ESceneCaptureCompositeMode::SCCM_Composite;
        if (C.Cap.TextureTarget != nullptr)
            C.Cap.TextureTarget.ClearColor = FLinearColor(0, 0, 0, 1);
    }

    void CheckPictureAlpha()
    {
        if (CamL == nullptr || CamL.Cap.TextureTarget == nullptr)
            return;
        UTextureRenderTarget2D T = CamL.Cap.TextureTarget;
        int W = T.SizeX;
        int H = T.SizeY;
        if (W < 8 || H < 8)
            return;
        TArray<float> Xs;
        TArray<float> Ys;
        Xs.Add(0.5); Ys.Add(0.5);
        Xs.Add(0.25); Ys.Add(0.5);
        Xs.Add(0.75); Ys.Add(0.5);
        Xs.Add(0.5); Ys.Add(0.25);
        Xs.Add(0.5); Ys.Add(0.75);
        int Low = 0;
        for (int k = 0; k < 5; k++)
        {
            FColor Px = Rendering::ReadRenderTargetPixel(T, Math::FloorToInt(W * Xs[k]), Math::FloorToInt(H * Ys[k]));
            if (Px.A < 128)
                Low++;
        }
        if (Low >= 4)
        {
            Opt.bAlphaFix = true;
            SaveOpt();
            ApplyAlphaFix(CamL);
            ApplyAlphaFix(CamR);
            bAlphaDone = true;
        }
    }

    AGvCam MakeCam(UTextureRenderTarget2D RT)
    {
        AGvCam C = Cast<AGvCam>(SpawnActor(AGvCam::StaticClass(), FVector(0, 0, 0), FRotator(0, 0, 0)));
        C.Cap.TextureTarget = RT;
        C.Cap.FOVAngle = Opt.Fov;
        C.Cap.CaptureSource = ESceneCaptureSource::SCS_FinalColorLDR;
        // One fixed brightness on both cameras (per-camera auto exposure made the halves differ).
        C.Cap.PostProcessSettings.bOverride_AutoExposureMinBrightness = true;
        C.Cap.PostProcessSettings.bOverride_AutoExposureMaxBrightness = true;
        C.Cap.PostProcessSettings.AutoExposureMinBrightness = 0.25;
        C.Cap.PostProcessSettings.AutoExposureMaxBrightness = 0.25;
        // No motion blur: a clean, sharp picture.
        C.Cap.PostProcessSettings.bOverride_MotionBlurAmount = true;
        C.Cap.PostProcessSettings.MotionBlurAmount = 0.0;
        C.Cap.PostProcessBlendWeight = 1.0;
        ApplyLook(C);
        ApplyAlphaFix(C);
        if (Gameplay::GetPlayerPawn(0) != nullptr)
            C.Cap.HiddenActors.Add(Gameplay::GetPlayerPawn(0));
        return C;
    }

    // (Re)build the picture screen for the current fill / cinematic settings. Runs only on a click.
    void BuildScreen()
    {
        if (ViewL != nullptr)
            ViewL.RemoveFromParent();
        if (ViewR != nullptr)
            ViewR.RemoveFromParent();
        if (Screen != nullptr)
            Screen.RemoveFromParent();
        APlayerController PC = Gameplay::GetPlayerController(0);
        Screen = Cast<UGvScreen>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UGvScreen::StaticClass()), PC));
        Screen.Build(RT_L, RT_R, bTwo, Opt.bFill, Opt.bCinematic);
        if (ViewL != nullptr)
            Screen.AddInputViewer(ViewL, false);
        if (ViewR != nullptr)
            Screen.AddInputViewer(ViewR, true);
        if (ViewL != nullptr || ViewR != nullptr)
            bViewersShown = true;
        bSpeedSpotPlaced = false;      // re-apply the game speedometer's spot to the new Screen's speed texts
        Screen.PicL.SetVisibility(bMoving ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Hidden);
        if (Screen.PicR != nullptr)
            Screen.PicR.SetVisibility(bMoving ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Hidden);
        AppliedFill = Opt.bFill;
        AppliedCine = Opt.bCinematic;
        // Normal: under the game's HUD. Cinematic: over it, so only the picture shows.
        Screen.AddToViewport(Opt.bCinematic ? 300 : -100);
    }

    // Two ghosts: fill also picks the render target height (see StartWatch), so the cameras need new targets.
    void RefillCams()
    {
        if (!bTwo)
            return;                       // one ghost: fill changes nothing (full screen, always 1080 tall)
        int H = TwoH(960);
        RT_L = Rendering::CreateRenderTarget2D(960, H);
        RT_R = Rendering::CreateRenderTarget2D(960, H);
        AGvCam OldL = CamL;
        AGvCam OldR = CamR;
        CamL = MakeCam(RT_L);
        CamR = MakeCam(RT_R);
        if (OldL != nullptr)
            OldL.DestroyActor();
        if (OldR != nullptr && OldR != OldL)
            OldR.DestroyActor();
        NextGhostScan = 0;                // the new cameras start with an empty hidden list: scan now
        HideGhostBodies(Gameplay::GetRealTimeSeconds());
    }

    bool bSlotUsed = false;

    // Take our ghost out of the game's slot and let the game put your own best ghost back, the way it fills the
    // slot itself. Left there, our ghost stops the game loading the next one picked from the leaderboard.
    void GiveSlotBack()
    {
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GS == nullptr)
            return;
        GS.ResetAllReplaySlots(true, true);     // true, true: keep the downloaded ghost files
        GS.QueueBestLocalGhostForCurrentLevel(0);
    }

    // bFinished: both ghosts reached the end -> back to the start of the level (unless the setting says
    // stay) and the list opens again with the same picks, not watching yet.
    void StopWatch(bool bFinished)
    {
        if (bWatchMenu)
            CloseWatchMenu();
        bWatching = false;
        RestoreHud();
        StopInputViewers();
        if (Screen != nullptr)
            Screen.RemoveFromParent();
        Screen = nullptr;
        if (CamL != nullptr)
            CamL.DestroyActor();
        if (CamR != nullptr)
            CamR.DestroyActor();
        CamL = nullptr;
        CamR = nullptr;
        UNewVholumeGameInstance GI = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
        // true = leave the viewer the way the game does itself, so it puts its own screen back (with false the
        // game's buttons and text could stay missing).
        if (GI != nullptr && GI.IsInGhostReplayPOV())
            GI.StopGhostPOV(true);
        bPov = false;
        GiveSlotBack();
        bSlotUsed = true;       // done once more when the list is closed
        if (bFinished)
        {
            if (!Opt.bStay)
            {
                ANewParkourCharacter P = Cast<ANewParkourCharacter>(Gameplay::GetPlayerPawn(0));
                if (P != nullptr)
                    P.BeginNewRunFromStart();
                ReopenAt = Gameplay::GetRealTimeSeconds() + 0.6;
            }
        }
        else
            SetPicker(true);
    }

    // Position and view at time T in a recording; after its end it stays on the last frame.
    bool FrameAt(FGhostReplayData& D, int& Idx, float64 T, FVector& Loc, FRotator& Rot)
    {
        int N = D.Frames.Num();
        if (N < 2)
            return false;
        if (Idx >= N - 1 || D.Frames[Idx].TimeSeconds > T)
            Idx = 0;
        while (Idx < N - 2 && D.Frames[Idx + 1].TimeSeconds <= T)
            Idx++;
        FGhostFrameSample F0 = D.Frames[Idx];
        FGhostFrameSample F1 = D.Frames[Idx + 1];
        float64 Span = F1.TimeSeconds - F0.TimeSeconds;
        float64 A = Span > 0 ? Math::Clamp((T - F0.TimeSeconds) / Span, 0.0, 1.0) : 0.0;
        Loc = F0.Location + (F1.Location - F0.Location) * A;
        float64 DY = F1.Rotation.Yaw - F0.Rotation.Yaw;
        if (DY > 180) DY -= 360;
        if (DY < -180) DY += 360;
        float64 DP = F1.Rotation.Pitch - F0.Rotation.Pitch;
        if (DP > 180) DP -= 360;
        if (DP < -180) DP += 360;
        Rot = FRotator(F0.Rotation.Pitch + DP * A, F0.Rotation.Yaw + DY * A, 0);
        return true;
    }

    // Horizontal speed at time T in cm/s (X/Y only, no Z): the recorded velocity, blended between the two
    // samples the same way FrameAt blends the position (ghost files are 20 samples a second).
    float64 SpeedAt(FGhostReplayData& D, int Idx, float64 T)
    {
        int N = D.Frames.Num();
        if (N < 2)
            return 0;
        int I = Math::Clamp(Idx, 0, N - 2);
        float64 Span = D.Frames[I + 1].TimeSeconds - D.Frames[I].TimeSeconds;
        float64 A = Span > 0 ? Math::Clamp((T - D.Frames[I].TimeSeconds) / Span, 0.0, 1.0) : 0.0;
        FVector V = D.Frames[I].Velocity + (D.Frames[I + 1].Velocity - D.Frames[I].Velocity) * A;
        return Math::Sqrt(V.X * V.X + V.Y * V.Y);
    }

    // cm/s as a whole number in the game's own speed unit ("u" = Unreal units = cm/s, as the
    // game's player box shows). Flip this one constant if the HUD speedometer is km/h or m/s.
    FString SpeedText(float64 CmPerSec)
    {
        int Sp = Math::RoundToInt(CmPerSec * GV_SPEED_SCALE);
        return f"{Sp}u";
    }

    // Movement word for a ghost frame, shown after the two-ghost speed.
    FString WordFor(FGhostFrameSample F)
    {
        int PM = int(F.AnimationData.ParkourMode);
        int MM = int(F.AnimationData.MovementMode);
        float64 Vx = F.Velocity.X;
        float64 Vy = F.Velocity.Y;
        float64 H = Math::Sqrt(Vx * Vx + Vy * Vy);
        if (F.AnimationData.bIsSliding || PM == 6)
            return "SLIDE";
        if (PM == 1 || PM == 2)
            return "WALLRUN";
        if (PM == 3)
            return "CLIMB";
        if (PM == 4)
            return "LEDGE";
        if (PM == 5)
            return "VAULT";
        if (PM == 8)
            return "CROUCH";
        if (MM == 3)
            return "AIR";
        if (H > 100.0)
            return "RUN";
        return "STAND";
    }

    // Wall run (ParkourMode 1/2) is only stamped while the trace succeeds; the ghost records one
    // frame per 0.05 s, so a wall hop can leave AIR samples next to the wall-run sample.
    bool NearWallRun(FGhostReplayData& D, int IdxIn, float64 Window)
    {
        int N = D.Frames.Num();
        if (N <= 0)
            return false;
        int Idx = Math::Clamp(IdxIn, 0, N - 1);
        float64 T = D.Frames[Idx].TimeSeconds;
        for (int I = Idx - 1; I >= 0; I--)
        {
            if (T - D.Frames[I].TimeSeconds > Window)
                break;
            int PM = int(D.Frames[I].AnimationData.ParkourMode);
            if (PM == 1 || PM == 2)
                return true;
        }
        for (int I = Idx + 1; I < N; I++)
        {
            if (D.Frames[I].TimeSeconds - T > Window)
                break;
            int PM = int(D.Frames[I].AnimationData.ParkourMode);
            if (PM == 1 || PM == 2)
                return true;
        }
        return false;
    }

    // Launch pad / vault launch: vertical speed crosses 1100 cm/s in one 0.05 s step. Normal and wall
    // jumps top out ~650-750; landing ends at vz <= 0. There is no launch flag in the frame.
    bool IsLaunchFrame(FGhostReplayData& D, int Idx)
    {
        if (Idx <= 0 || Idx >= D.Frames.Num())
            return false;
        int PM = int(D.Frames[Idx].AnimationData.ParkourMode);
        if (PM == 1 || PM == 2 || PM == 3)
            return false;
        float64 Z0 = D.Frames[Idx - 1].Velocity.Z;
        float64 Z1 = D.Frames[Idx].Velocity.Z;
        return Z1 > 1100.0 && Z0 <= 1100.0;
    }

    bool RecentLaunch(FGhostReplayData& D, int IdxIn, float64 Hold)
    {
        int N = D.Frames.Num();
        if (N <= 0)
            return false;
        int Idx = Math::Clamp(IdxIn, 0, N - 1);
        float64 T = D.Frames[Idx].TimeSeconds;
        for (int I = Idx; I >= 0; I--)
        {
            if (T - D.Frames[I].TimeSeconds > Hold)
                break;
            if (IsLaunchFrame(D, I))
                return true;
        }
        return false;
    }

    float64 FlatSpeed(FGhostFrameSample F) { return Math::Sqrt(F.Velocity.X * F.Velocity.X + F.Velocity.Y * F.Velocity.Y); }
    bool IsAirSample(FGhostFrameSample F) { return int(F.AnimationData.MovementMode) == 3; }
    bool IsJumpSample(FGhostReplayData& D, int I)
    {
        if (I <= 0 || I >= D.Frames.Num()) return false;
        FGhostFrameSample A = D.Frames[I - 1]; FGhostFrameSample B = D.Frames[I];
        if (!IsAirSample(A) || !IsAirSample(B)) return false;
        float64 Z = B.Velocity.Z;
        return Z >= 600.0 && Z <= 880.0 && Z - A.Velocity.Z > 450.0 && A.Velocity.Z < 350.0;
    }
    bool JumpWithin(FGhostReplayData& D, int I, float64 Span)
    {
        float64 T = D.Frames[I].TimeSeconds;
        for (int K = I - 1; K >= 0; K--)
        {
            if (T - D.Frames[K].TimeSeconds > Span) break;
            if (IsJumpSample(D, K)) return true;
        }
        return false;
    }
    bool WallRunBefore(FGhostReplayData& D, int I, float64 Window)
    {
        if (I < 0) return false;
        float64 T = D.Frames[I].TimeSeconds;
        for (int K = I; K >= 0; K--)
        {
            if (T - D.Frames[K].TimeSeconds > Window) break;
            int PM = int(D.Frames[K].AnimationData.ParkourMode);
            if (PM == 1 || PM == 2) return true;
        }
        return false;
    }
    bool IsWallJumpSample(FGhostReplayData& D, int I)
    {
        if (!IsJumpSample(D, I)) return false;
        FGhostFrameSample A = D.Frames[I - 1]; FGhostFrameSample B = D.Frames[I];
        int PMA = int(A.AnimationData.ParkourMode);
        if (PMA == 1 || PMA == 2) return true;
        float64 H0 = FlatSpeed(A); float64 H1 = FlatSpeed(B);
        if (H0 > 300.0 && H1 > 300.0)
        {
            float64 Cross = A.Velocity.X * B.Velocity.Y - A.Velocity.Y * B.Velocity.X;
            float64 Dot = A.Velocity.X * B.Velocity.X + A.Velocity.Y * B.Velocity.Y;
            if (Math::Abs(Cross) / (H0 * H1) > 0.21 || Dot < 0.0) return true;
            if (Math::Abs(H1 - H0) > 200.0) return true;
        }
        if (WallRunBefore(D, I - 1, 0.35) && JumpWithin(D, I, 0.50)) return true;
        return false;
    }
    float64 FallingTimeBefore(FGhostReplayData& D, int I)
    {
        int J = I - 1;
        if (J < 0 || J >= D.Frames.Num()) return 0;
        FGhostFrameSample F = D.Frames[J];
        if (!IsAirSample(F) || F.Velocity.Z >= 0) return 0;
        float64 TEnd = F.TimeSeconds;
        int K = J;
        while (K > 0)
        {
            FGhostFrameSample P = D.Frames[K - 1];
            if (!IsAirSample(P)) return TEnd - D.Frames[K].TimeSeconds;
            if (P.Velocity.Z >= 0)
            {
                float64 Z0 = P.Velocity.Z; float64 Z1 = D.Frames[K].Velocity.Z;
                float64 Span = D.Frames[K].TimeSeconds - P.TimeSeconds;
                float64 Frac = (Z0 - Z1) > 0 ? Z0 / (Z0 - Z1) : 0.0;
                return TEnd - (P.TimeSeconds + Span * Math::Clamp(Frac, 0.0, 1.0));
            }
            K--;
            if (TEnd - D.Frames[K].TimeSeconds > 1.0) break;
        }
        return TEnd - D.Frames[K].TimeSeconds;
    }
    bool CoyoteArmed(FGhostReplayData& D, int I)
    {
        int Lo = Math::Max(0, I - 40);
        for (int K = I - 1; K >= Lo; K--)
        {
            FGhostFrameSample F = D.Frames[K];
            if (int(F.AnimationData.MovementMode) == 1) return true;
            int PM = int(F.AnimationData.ParkourMode);
            if (PM == 1 || PM == 2) return true;
            if (IsJumpSample(D, K)) return false;
        }
        return false;
    }
    bool IsCoyoteJumpSample(FGhostReplayData& D, int I)
    {
        if (!IsJumpSample(D, I)) return false;
        if (IsWallJumpSample(D, I)) return false;
        FGhostFrameSample A = D.Frames[I - 1]; FGhostFrameSample B = D.Frames[I];
        int PMA = int(A.AnimationData.ParkourMode);
        if (PMA != 0 && PMA != 6 && PMA != 8) return false;
        if (B.HopQuality > 0.005) return false;
        if (JumpWithin(D, I, 0.50)) return false;
        if (FallingTimeBefore(D, I) > 0.36) return false;
        return CoyoteArmed(D, I);
    }
    bool RecentJumpKind(FGhostReplayData& D, int Idx, float64 Hold, bool bCoyote)
    {
        float64 T = D.Frames[Idx].TimeSeconds;
        for (int K = Idx; K >= 0; K--)
        {
            if (T - D.Frames[K].TimeSeconds > Hold) break;
            if (bCoyote ? IsCoyoteJumpSample(D, K) : IsWallJumpSample(D, K)) return true;
        }
        return false;
    }
    // A hop that counts for the flash: graded perfect by the game (HopQuality 1.0), or any graded hop that kept
    // its speed (horizontal speed at the hop sample is not below the sample before).
    bool IsGoodHop(FGhostReplayData& D, int Idx)
    {
        if (Idx < 0 || Idx >= D.Frames.Num())
            return false;
        float64 Q = D.Frames[Idx].HopQuality;
        if (Q >= 0.999)
            return true;
        if (Q <= 0.0 || Idx == 0)
            return false;
        return FlatSpeed(D.Frames[Idx]) >= FlatSpeed(D.Frames[Idx - 1]) * 0.995;
    }

    float64 HopGateSpeed(FGhostReplayData& D, int Idx)
    {
        float64 S = D.Frames[Idx].Velocity.Size();
        if (Idx > 0) S = Math::Max(S, D.Frames[Idx - 1].Velocity.Size());
        return S;
    }
    // Same glint for both sides, whatever the theme: bright yellow.
    FLinearColor HopFlashColour(FLinearColor Base)
    {
        return FLinearColor(1.0, 0.95, 0.1, 1.0);
    }

    // Word for a sampled frame with the recoverable extras (wall run ±0.1 s, launch held 0.3 s).
    FString WordForAt(FGhostReplayData& D, int IdxIn)
    {
        int N = D.Frames.Num();
        if (N <= 0)
            return "";
        int Idx = Math::Clamp(IdxIn, 0, N - 1);
        FString W = WordFor(D.Frames[Idx]);
        if (W == "AIR")
        {
            if (RecentLaunch(D, Idx, 0.3))
                return "LAUNCH";
            if (RecentJumpKind(D, Idx, 0.25, true))
                return "COYOTE";
            if (RecentJumpKind(D, Idx, 0.20, false))
                return "WALLRUN";
            if (NearWallRun(D, Idx, 0.1))
                return "WALLRUN";
        }
        return W;
    }

    // One picture of the watch (one ghost, or one half of two): the recording only has position and look
    // direction, so the camera gets a little of what the game's own camera does, worked out from the ghost's
    // own velocity: lean into sideways movement, wider field of view at speed, a dip on landing (with the
    // game's landing sound), lower eye while sliding, a faint rumble.
    // The game's own sounds: 0 landing, 1 jump, 2 slide start, 3 slide end. Played flat (2D) at the listener, because the
    // sound only has to be heard, not placed. Landing / slide come from the surface under your own character.
    void CineFx(float64 Now, FVector& Eye, FRotator& Rot, FGhostReplayData& D, int Frame, AGvCam Cam, FGvCine& S)
    {
        float64 Dt = Math::Clamp(Now - S.Last, 0.0, 0.1);
        S.Last = Now;
        int N = D.Frames.Num();
        if (N < 2 || Cam == nullptr)
            return;
        if (!Opt.bFeel)
        {
            // Steady camera: just the ghost's own view at your field of view, no lean, dip, slide eye or rumble.
            S.Fov = Opt.Fov;
            Cam.Cap.FOVAngle = Opt.Fov;
            return;
        }
        int Ix = Math::Clamp(Frame, 0, N - 1);
        FVector V = D.Frames[Ix].Velocity;
        int Mode = int(D.Frames[Ix].AnimationData.MovementMode);
        bool bSlide = D.Frames[Ix].AnimationData.bIsSliding;
        bool bAir = Mode == 3;
        float64 Sp = Math::Sqrt(V.X * V.X + V.Y * V.Y);
        float64 Yaw = Rot.Yaw * 0.017453292;
        float64 Side = Sp > 100 ? (V.X * -Math::Sin(Yaw) + V.Y * Math::Cos(Yaw)) / Sp : 0.0;
        float64 K = Math::Min(1.0, Dt * 6.0);
        S.Roll += (Math::Clamp(Side, -1.0, 1.0) * 5.0 - S.Roll) * K;
        float64 FovTo = Opt.Fov + Math::Clamp((Sp - 900.0) / 1700.0, 0.0, 1.0) * 14.0;
        S.Fov += (FovTo - S.Fov) * Math::Min(1.0, Dt * 4.0);
        Cam.Cap.FOVAngle = S.Fov;
        // Landings from the vertical speed between two recorded samples (the file is 20 samples a second, so the ground
        // frames themselves are rarely in it): a fast fall that stops is a landing, shown as a small dip of the camera.
        if (Ix > S.Ix && Ix > 0)
        {
            float64 Z0 = D.Frames[Ix - 1].Velocity.Z;
            float64 Dz = V.Z - Z0;
            if (Z0 < -350 && Dz > 300)
            {
                S.LandAt = Now;
                S.LandAmt = Math::Clamp(Math::Abs(Z0) / 1200.0, 0.2, 1.0);
            }
        }
        S.Ix = Ix;
        S.bSlide = bSlide;
        S.bAir = bAir;
        float64 T = Now - S.LandAt;
        float64 Dip = T < 0.5 ? S.LandAmt * Math::Exp(-T * 9.0) : 0.0;
        S.Eye += ((bSlide ? -22.0 : 0.0) - S.Eye) * Math::Min(1.0, Dt * 8.0);
        float64 Rum = Math::Clamp(Sp / 2600.0, 0.0, 1.0);
        Eye.Z += S.Eye - 14.0 * Dip + Math::Sin(Now * 41.0) * 0.9 * Rum;
        Rot.Pitch += -3.0 * Dip + Math::Sin(Now * 53.0) * 0.15 * Rum;
        Rot.Roll = S.Roll + Math::Sin(Now * 29.0) * 0.12 * Rum;
    }

    // Fresh camera-feel state for a new watch.
    void ResetCine(FGvCine& S, float64 Now, float64 Fov)
    {
        S.Last = Now; S.Roll = 0; S.Fov = Fov; S.Eye = 0; S.LandAt = -10; S.LandAmt = 0; S.Ix = 0; S.bAir = false; S.bSlide = false;
    }

    void WatchTick(APlayerController PC, float64 Now)
    {
        LastReal = Now;
        if (Pressed(PC, EKeys::F5, 0))
        {
            if (bWatchMenu)
                CloseWatchMenu();
            else
                OpenWatchMenu();
        }
        if (bWatchMenu)
        {
            if (TypeTick(PC))
                RefreshPicker();
            if (PC.WasInputKeyJustPressed(EKeys::MouseScrollUp))
                Top = Math::Max(0, Top - 3);
            if (PC.WasInputKeyJustPressed(EKeys::MouseScrollDown))
                Top = Math::Clamp(Top + 3, 0, Math::Max(0, Ghosts.Num() - GV_ROWS));
            if (QFiles.Num() > 0)
                PumpScan(2);
            RefreshPicker();
            if (bOptionsOpen)
                RefreshOptions();
        }
        UNewVholumeGameInstance GI = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
        UGhostReplaySubsystem GS = GetGhostReplaySubsystem();
        if (GI == nullptr || GS == nullptr)
            return;
        // Give the loaded ghost a moment to spawn, then enter the game's ghost camera on it.
        if (!bPov && !bLoaded)
        {
            if (Now >= NextPovTry)
            {
                bLoaded = GS.ForceLoadGhostSlot(WatchLead, "", 0);
                NextPovTry = Now + 0.3;
                if (bLoaded)
                {
                    WatchStart = Now;
                    bRestarted = false;
                }
                else if (Now - WatchStart > 4)
                {
                    StopWatch(false);
                    Say("The game would not load that ghost. Try again.");
                }
            }
            return;
        }
        if (!bPov)
        {
            if (Now - WatchStart < 0.4)
                return;
            if (!bRestarted)
            {
                GS.RestartAllReplays(true);
                bRestarted = true;
                NextPovTry = Now + 0.3;
                return;
            }
            if (Now < NextPovTry)
                return;
            NextPovTry = Now + 0.4;
            GI.GhostSeePOV(Now - WatchStart < 2.5 ? 0 : -1);
            if (GI.IsInGhostReplayPOV())
            {
                bPov = true;
                PovSince = Now;
                bMoving = false;
            }
            else if (Now - WatchStart > 6)
            {
                StopWatch(false);
                Say("The game's ghost viewer did not open. Try again.");
            }
            return;
        }
        // Left the ghost camera with the game's own key (Esc): back to the list.
        if (!GI.IsInGhostReplayPOV())
        {
            StopWatch(false);
            return;
        }
        HideGhostBodies(Now);
        TweakHud();
        PlaceSpeedSpots();
        // The game opened something over us (Tab leaderboard, pause menu): hide until it closes.
        // (Not for our own list: the picture stays behind it, paused, so the settings can be judged on it.)
        if (PC.bShowMouseCursor && !bWatchMenu)
        {
            AtEndSince = -1;
            Screen.SetVisibility(ESlateVisibility::Collapsed);
            return;
        }
        Screen.SetVisibility(ESlateVisibility::HitTestInvisible);
        // The game's ghost clock drives both halves (timeline, pause, rewind, precision mode are the game's).
        Clock = GI.GetGhostPOVCurrentTime();
        // Pictures stay black until the game's ghost clock is running (no flash of the start spot). If it does
        // not start, load the ghost again and retry; after two retries go back to the list instead of hanging.
        if (!bMoving)
        {
            if (Clock > 0.01)
            {
                bMoving = true;
                if (!Opt.bCinematic)
                    Screen.Set(Screen.Help, "F5 list and settings (pauses)", FLinearColor(1, 1, 1, 0.6));
                Screen.PicL.SetVisibility(ESlateVisibility::HitTestInvisible);
                if (Screen.PicR != nullptr)
                    Screen.PicR.SetVisibility(ESlateVisibility::HitTestInvisible);
            }
            else
            {
                Screen.PicL.SetVisibility(ESlateVisibility::Hidden);
                if (Screen.PicR != nullptr)
                    Screen.PicR.SetVisibility(ESlateVisibility::Hidden);
                if (Now - PovSince > 10)
                {
                    GI.StopGhostPOV(false);
                    bPov = false;
                    Retries++;
                    if (Retries <= 1)
                        GS.ClearAllReplays();
                    if (Retries > 1)
                    {
                        StopWatch(false);
                        Say("The game's ghost viewer did not start. Try again.");
                        return;
                    }
                    bLoaded = GS.ForceLoadGhostSlot(WatchLead, "", 0);
                    NextPovTry = Now;
                    bRestarted = false;
                    WatchStart = Now;
                }
                return;
            }
        }
        if (bMoving && !bAlphaDone)
        {
            AlphaTick++;
            if (AlphaTick == 40 || AlphaTick == 90)
                CheckPictureAlpha();
            if (AlphaTick >= 90)
                bAlphaDone = true;
        }
        ClockA = Clock;
        ClockB = Clock;
        float64 Total = GI.GetGhostPOVTotalDuration();
        bool bAtEnd = Total > 0 && Clock >= Total - 0.05;
        if (!bAtEnd || bWatchMenu || bOptionsOpen || Gameplay::IsGamePaused())
            AtEndSince = -1;
        else if (AtEndSince < 0)
            AtEndSince = Now;
        else if (Now - AtEndSince > 1.5)
        {
            StopWatch(true);
            return;
        }
        FVector LocA;
        FRotator RotA;
        FVector LocB;
        FRotator RotB;
        if (!FrameAt(DataA, FrameA, ClockA, LocA, RotA))
            return;
        if (bTwo && !FrameAt(DataB, FrameB, ClockB, LocB, RotB))
            return;
        // Perfect hop flash: HopQuality 1.0 is a perfect hop as graded by the game itself (no speed gate; the game only shows its feedback at landing speed
        // 2600+ (ReportHopGrade), so keep the same gate. 0.3 s of ghost time on that sample.
        if (DataA.Frames[FrameA].TimeSeconds != SeenFrameTA)
        {
            if (DataA.Frames[FrameA].TimeSeconds < SeenFrameTA)
                HopFlashA = -100;
            SeenFrameTA = DataA.Frames[FrameA].TimeSeconds;
            if (IsGoodHop(DataA, FrameA))
                HopFlashA = SeenFrameTA;
        }
        if (bTwo && DataB.Frames[FrameB].TimeSeconds != SeenFrameTB)
        {
            if (DataB.Frames[FrameB].TimeSeconds < SeenFrameTB)
                HopFlashB = -100;
            SeenFrameTB = DataB.Frames[FrameB].TimeSeconds;
            if (IsGoodHop(DataB, FrameB))
                HopFlashB = SeenFrameTB;
        }
        FVector Eye = FVector(0, 0, 60);
        FVector EyeR = Eye;
        FHitResult Hit;
        bool bBLeft = bTwo && Opt.bSwap;
        if (bTwo)
        {
            int MaskA = int(DataA.Frames[FrameA].InputMask);
            int MaskB = int(DataB.Frames[FrameB].InputMask);
            LastKL = bBLeft ? MaskB : MaskA;
            LastKR = bBLeft ? MaskA : MaskB;
        }
        // Camera movement is an option (off by default): each half follows its own ghost (swap only changes the side).
        if (bBLeft)
            CineFx(Now, Eye, RotB, DataB, FrameB, CamL, CineL);
        else
            CineFx(Now, Eye, RotA, DataA, FrameA, CamL, CineL);
        if (bTwo && CamR != nullptr)
        {
            if (bBLeft)
                CineFx(Now, EyeR, RotA, DataA, FrameA, CamR, CineR);
            else
                CineFx(Now, EyeR, RotB, DataB, FrameB, CamR, CineR);
        }
        // Field of view changed in Settings: the cameras read it only when they are made, so apply it now.
        if (Opt.Fov != AppliedFov)
        {
            AppliedFov = Opt.Fov;
            CineL.Fov = Opt.Fov;
            CineR.Fov = Opt.Fov;
            CamL.Cap.FOVAngle = Opt.Fov;
            if (CamR != nullptr)
                CamR.Cap.FOVAngle = Opt.Fov;
            if (Gameplay::IsGamePaused())      // paused behind F5: the captures do not redraw by themselves
            {
                CamL.Cap.CaptureScene();
                if (CamR != nullptr)
                    CamR.Cap.CaptureScene();
            }
        }
        // Fill / cinematic changed: layout, bars and z-order were fixed when the screen was built.
        bool bNewCams = Opt.bFill != AppliedFill;
        if (bNewCams)
            RefillCams();
        if (bNewCams || Opt.bCinematic != AppliedCine)
            BuildScreen();
        if (bTwo)
            KeepInputViewers(Now);
        CamL.SetActorLocationAndRotation((bBLeft ? LocB : LocA) + Eye, bBLeft ? RotB : RotA, false, Hit, false);
        if (bTwo)
            CamR.SetActorLocationAndRotation((bBLeft ? LocA : LocB) + EyeR, bBLeft ? RotA : RotB, false, Hit, false);
        // New cameras made behind F5: the game is paused, so draw one frame now that they sit in place.
        if (bNewCams && Gameplay::IsGamePaused())
        {
            CamL.Cap.CaptureScene();
            if (CamR != nullptr)
                CamR.Cap.CaptureScene();
        }
        FString TA = ClockA >= LenA ? TimeText(ExactA) + "  finished" : TimeText(ClockA);
        FString TB = ClockB >= LenB ? TimeText(ExactB) + "  finished" : TimeText(ClockB);
        Screen.SetBar(bBLeft ? 1 : 0, ClockA / LenA, GvBlue());
        if (bTwo)
            Screen.SetBar(bBLeft ? 0 : 1, ClockB / LenB, GvGold());
        bool bText = !Opt.bNoLabels && !Opt.bCinematic;
        // Movement word only while the input viewers are shown (same test as the viewers themselves).
        bool bWord = bTwo && !Opt.bCinematic && GI != nullptr && GI.IsInputViewerVisible();
        float64 SpA = ClockA >= LenA ? 0.0 : SpeedAt(DataA, FrameA, ClockA);
        float64 SpB = 0;
        if (bTwo)
            SpB = ClockB >= LenB ? 0.0 : SpeedAt(DataB, FrameB, ClockB);
        // Speeds sit in the game's own speedometer spot; fall back to the name label only if it was not found.
        FString La = "";
        FString Lb = "";
        if (bText)
        {
            // Name with its running clock under it on each side (two ghosts: one clock per half).
            La = NameA + "\n" + TA;
            Lb = NameB + "\n" + TB;
            if (!bHaveSpeedSlot)
            {
                if (bTwo)
                {
                    La += "\n" + SpeedText(SpA) + (bWord ? "  " + WordForAt(DataA, FrameA) : "");
                    Lb += "\n" + SpeedText(SpB) + (bWord ? "  " + WordForAt(DataB, FrameB) : "");
                }
                else
                {
                    La += "\n" + SpeedText(SpA);
                    Lb += "\n" + SpeedText(SpB);
                }
            }
        }
        float64 D = 0;
        int K = 0;
        if (bTwo && bLive && bText)
        {
            La += "\n" + Signed(-DeltaFor(true));
            Lb += "\n" + Signed(DeltaFor(false));
            if (Opt.bShowCp && LiveSplit(D, K))
            {
                int NC = CpA.Num();
                FString At = K > NC ? "finish" : f"checkpoint {K}/{NC}";
                La += "\n" + At + "  " + Signed(-D);
                Lb += "\n" + At + "  " + Signed(D);
            }
        }
        Screen.Set(Screen.LabelL, bBLeft ? Lb : La, bBLeft ? GvGold() : GvBlue());
        Screen.Set(Screen.LabelR, bBLeft ? La : Lb, bBLeft ? GvBlue() : GvGold());
        bool bSpeed = bText && bHaveSpeedSlot;
        bool bFlashA = ClockA - HopFlashA >= 0.0 && ClockA - HopFlashA < 0.5;
        bool bFlashB = bTwo && ClockB - HopFlashB >= 0.0 && ClockB - HopFlashB < 0.5;
        FString WordL = bWord ? "  " + WordForAt(bBLeft ? DataB : DataA, bBLeft ? FrameB : FrameA) : "";
        FString WordR = bWord ? "  " + WordForAt(bBLeft ? DataA : DataB, bBLeft ? FrameA : FrameB) : "";
        FLinearColor ColL = bBLeft ? GvGold() : GvBlue();
        FLinearColor ColR = bBLeft ? GvBlue() : GvGold();
        if (bTwo && (bBLeft ? bFlashB : bFlashA))
            ColL = HopFlashColour(ColL);
        if (bTwo && (bBLeft ? bFlashA : bFlashB))
            ColR = HopFlashColour(ColR);
        Screen.Set(Screen.SpeedL, bSpeed ? SpeedText(bBLeft ? SpB : SpA) + WordL : "", ColL);
        Screen.Set(Screen.SpeedR, bSpeed && bTwo ? SpeedText(bBLeft ? SpA : SpB) + WordR : "", ColR);
        Screen.SpeedL.SetVisibility(bSpeed ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        Screen.SpeedR.SetVisibility(bSpeed && bTwo ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        if (!Opt.bCinematic)
            Screen.Set(Screen.Help, "F5 list and settings (pauses)", FLinearColor(1, 1, 1, 0.6));
        else
        {
            // Cinematic: only the picture. Our thin timeline shows while the clock is still (paused) and for a moment after a playback key.
            if (Math::Abs(Clock - PrevClock) > 0.002)
                LastMoveReal = Now;
            PrevClock = Clock;
            bool bKey = Pressed(PC, EKeys::SpaceBar, 20) || Pressed(PC, EKeys::Left, 21) || Pressed(PC, EKeys::Right, 22)
                || Pressed(PC, EKeys::Up, 23) || Pressed(PC, EKeys::Down, 24);
            if (bKey)
                BarUntil = Now + 2.5;
            Screen.ShowBars(Now - LastMoveReal > 0.3 || Now < BarUntil);
        }
    }
}
