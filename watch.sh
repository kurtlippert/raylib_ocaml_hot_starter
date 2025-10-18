# Run in separate terminal to automatically rebuild game logic
# NOTE: This is helpful for hot-reloading
watchexec -w game_logic -e ml -- \
  'dune build game_logic/game_logic.cmxs && echo "🔁 Rebuilt plugin at $(date)"'
