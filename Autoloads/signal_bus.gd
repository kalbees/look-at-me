extends Node
@warning_ignore_start("unused_signal")

signal interacted(player)
signal toggle_movement(enabled)
signal draggable_dropped(draggable)
signal puzzle_solved(puzzle)
signal puzzle_piece_solved
signal can_interact_hover(collider)
signal stop_interact_hover
signal puzzle_status(status)
signal already_solved
signal remove_requested(gear)
signal select_tower(tower)
signal deselect_tower(tower)
signal day_started(day)
signal day_ended(day)
signal all_puzzles_complete
signal solve_tower(tower)
signal change_computer_data(data)
signal ready_to_send
signal readings_sent
signal send_somni_audio(audio)
signal fade_to_black
signal fade_start
signal fade_end
signal cutscene_playing
signal cutscene_not_playing
signal change_replay_time(min, max)
signal thought(message)
signal change_somni_ambient
signal change_wind_ambient
