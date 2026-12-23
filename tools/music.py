"""Original tunes. Each bar is 16 sixteenth-notes: a note name plays, '.' holds, '-' rests.
A trailing '~' makes a note shimmer between octaves."""


def gallop(r, up=None):                          # bouncy octave bass
    n, o = r[:-1], int(r[-1])
    hi = up or f"{n}{o + 1}"
    return f"{r} . {r} {r} {hi} . {r} . {r} . {r} {r} {hi} . {hi} ."


def eighths(r):
    return " ".join([r, "."] * 8)


BEAT = "k . h . s . h k . . k . s . h h"
FILL = "k . h . s . s . k . s . s s s s"
FOUR = "k . h . k . h . k . h . k . h ."
NONE = ". " * 16

SELECT = [
    ("A4 . . C5 . . E5 . . . D5 . C5 . D5 .", gallop("A2"), BEAT),
    ("C5 . . A4 . . F4 . . . A4 . C5 . F5 .", gallop("F2"), BEAT),
    ("D5 . . B4 . . G4 . B4 . D5 . G5 . F5 .", gallop("G2"), BEAT),
    ("E5 . . . . . B4 . E5 . D5 . B4 . G4 .", gallop("E2"), FILL),
    ("A4 . . C5 . . E5 . . . D5 . C5 . D5 .", gallop("A2"), BEAT),
    ("F5 . . E5 . . C5 . . . A4 . C5 . D5 .", gallop("F2"), BEAT),
    ("D5 . . G5 . . D5 . B4 . D5 . E5 . F5 .", gallop("G2"), BEAT),
    ("E5 . . . . . . . G#4 . B4 . E5 . G#5 .", gallop("E2"), FILL),
    ("A5~ . . G5~ . . E5~ . A5~ . . G5~ . . E5~ .", gallop("A2"), BEAT),
    ("F5~ . . E5~ . . C5~ . F5~ . . E5~ . . C5~ .", gallop("F2"), BEAT),
    ("G5~ . . E5~ . . C5~ . G5~ . . A5~ . . G5~ .", gallop("C3"), BEAT),
    ("D5 . . B4 . . D5 . G5 . F5 . E5 . D5 .", gallop("G2"), FILL),
    ("C5 . E5 . A5 . E5 . C5 . E5 . A5 . B5 .", gallop("A2"), BEAT),
    ("C6 . . . A5 . . F5 . . A5 . G5 . F5 .", gallop("F2"), BEAT),
    ("B5 . . . G5 . . D5 . . G5 . F5 . D5 .", gallop("G2"), BEAT),
    ("E5 . . E5 . . E5 . E5 . G#5 . B5 . . .", gallop("E2"), FILL)]
TITLE = [
    ("D4 . . . A4 . . . . . G4 . F4 . G4 .", eighths("D2"), FOUR),
    ("A4 . . . . . . . F4 . . . D4 . . .", eighths("D2"), FOUR),
    ("A#4 . . . D5 . . . . . C5 . A#4 . C5 .", eighths("A#2"), FOUR),
    ("A4 . . . . . . . C5 . . . E5 . . .", eighths("A2"), FILL),
    ("F5 . . E5 . . D5 . . . C5 . D5 . E5 .", gallop("D2"), BEAT),
    ("F5 . . G5 . . A5 . . . G5 . F5 . E5 .", gallop("A#2"), BEAT),
    ("D5 . . E5 . . F5 . . . E5 . D5 . C5 .", gallop("G2"), BEAT),
    ("C#5 . . . E5 . . . A5 . . . G5 . E5 .", gallop("A2"), FILL)]
INTRO = [
    ("E4 . E4 . G4 . A4 . B4 . A4 . G4 . A4 .", eighths("E2"), FOUR),
    ("B4 . B4 . D5 . E5 . . . D5 . B4 . D5 .", eighths("G2"), BEAT),
    ("E5 . D#5 . E5 . G5 . F#5 . E5 . D5 . D#5 .", gallop("C3"), BEAT),
    ("E5~ . . . . . . . E5 . E5 . E5 . . .", "E2 . . . . . . . E2 . E2 . E2 . . .", "k . . . . . . . s . s . s . . .")]
VICTORY = [
    ("C5 . C5 C5 C5 . E5 . G5 . E5 . G5 . C6 .", gallop("C3"), BEAT),
    ("A5 . . F5 . . A5 . G5 . . E5 . . G5 .", gallop("F2"), BEAT),
    ("F5 . . D5 . . G5 . . . F5 . E5 . D5 .", gallop("G2"), BEAT),
    ("C6~ . . . . . . . C6 . . . - . . .", "C3 . G2 . E2 . G2 . C3 . . . - . . .", "k . s . k s s s k . . . . . . .")]
GAMEOVER = [
    ("E5 . . D#5 . . D5 . . . C#5 . . . C5 .", "A2 . . . . . . . F2 . . . . . . .", NONE),
    ("B4 . . . . . . . - . . . . . . .", "E2 . . . . . . . - . . . . . . .", NONE)]
SONGS = [("TITLE", 7, 1, TITLE), ("SELECT", 6, 1, SELECT), ("INTRO", 6, 0, INTRO),
         ("VICTORY", 6, 0, VICTORY), ("GAMEOVER", 8, 0, GAMEOVER)]
