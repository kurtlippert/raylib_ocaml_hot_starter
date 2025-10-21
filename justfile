# Run in separate terminal to automatically rebuild game logic
# NOTE: This is helpful for hot-reloading
watch:
    watchexec -w my_game -e ml -- \
      'dune build && echo "🔁 Rebuilt plugin at $(date)"'

# Run the game (dev purposes generally)
dev:
    dune clean
    dune build
    _build/default/entry/entry.exe