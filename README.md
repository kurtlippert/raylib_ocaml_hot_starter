# raylib_ocaml_hot_starter
Starter raylib + ocaml project with hot reloading  
- Uses https://github.com/tjammer/raylib-ocaml
- Changing anything in [draw.ml](./my_game/draw/draw.ml) or [update.ml](./my_game/update/update.ml)
should inject new values into the game state without reinitializing it (hot-reload).
- Modifying anything in [state.ml](./my_game/state/state.ml) will reset the game state to it's default values, but shouldnt close the game window (live-reload).

## Demo
![Ocaml Raylib Hot Demo](ocaml_raylib_hot_demo.gif)

## Run
> **NOTE:** Uses [justfile](https://github.com/casey/just)  

> If you don't have or want `justfile`, you can copy+paste the commands
1. In a separate terminal window:  

   ```
   just watch
   ```
2. In a separate terminal window:  

   ```
   just dev
   ```

## Caveats / TODOs
- [ ] Fix issue where certain changes will cause the hot-reloading to fail (though I've yet to nail down the cause)
- [ ] Test with larger project to load test
