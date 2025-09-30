# mokr (mac-os-keyboard-remapper)
A quick and dirty keyboard remapper to control much of the things with useless Capslock key. Use existing tools outthere if you're not restricted from installing softwares in your device. If not, you're more than welcome to use this.

This tool maps Capslock into a new Shift key. 

```
Capslock + hjkl -> Vim movement
Capslock + } -> End
Capslock + { -> Home
Capslock + p -> Screenshot
```

## Installation
1. Needs to remap Capslock key into a Control(`^`) key through MacOS settings.
2. Compile using `switftc krr.swift`
3. `./krr`
4. Optionally add it to `~/.zshrc` to run it on startup

Known issues: End/Home doesn't work with the Terminal.

This was entirely vibe-coded 🙂