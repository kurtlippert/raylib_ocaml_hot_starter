# Run in separate terminal to automatically rebuild game logic
# NOTE: This is helpful for hot-reloading
watch:
    watchexec -w game_logic -e ml -- \
      'dune build game_logic/game_logic.cmxs && echo "🔁 Rebuilt plugin at $(date)"'

# Run the game (dev purposes generally)
dev:
    dune clean
    dune build
    _build/default/main/main.exe