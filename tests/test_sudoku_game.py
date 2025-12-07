"""
Tests for SudokuGame class
"""

import pytest

from sudoku_telnet_server.server import SudokuGame


class TestSudokuGame:
    """Test cases for the SudokuGame class."""

    def test_game_initialization(self):
        """Test that a game initializes correctly."""
        game = SudokuGame(difficulty="easy")
        assert game.difficulty == "easy"
        assert game.moves_made == 0
        assert len(game.grid) == 9
        assert len(game.grid[0]) == 9

    def test_puzzle_generation(self):
        """Test puzzle generation."""
        game = SudokuGame(difficulty="medium")
        game.generate_puzzle()

        # Check that we have a 9x9 grid
        assert len(game.grid) == 9
        assert all(len(row) == 9 for row in game.grid)

        # Check that solution exists and is valid
        assert len(game.solution) == 9
        assert all(len(row) == 9 for row in game.solution)

        # Solution should be complete (no zeros)
        assert all(cell != 0 for row in game.solution for cell in row)

        # Grid should have some empty cells
        empty_cells = sum(1 for row in game.grid for cell in row if cell == 0)
        assert empty_cells > 0

    def test_difficulty_levels(self):
        """Test different difficulty levels."""
        difficulties = {"easy": 35, "medium": 45, "hard": 55}

        for difficulty, expected_empty in difficulties.items():
            game = SudokuGame(difficulty=difficulty)
            game.generate_puzzle()

            empty_cells = sum(1 for row in game.grid for cell in row if cell == 0)

            # Should be close to expected (within a few cells due to randomness)
            assert abs(empty_cells - expected_empty) <= 2, (
                f"{difficulty}: expected ~{expected_empty}, got {empty_cells}"
            )

    def test_is_valid_move(self):
        """Test move validation."""
        game = SudokuGame()
        game.grid = [[0 for _ in range(9)] for _ in range(9)]

        # Empty grid - placing 5 at (0,0) should be valid
        game.grid[0][0] = 5
        assert game.is_valid_move(0, 0, 5)

        # Same row - placing another 5 should be invalid
        game.grid[0][1] = 5
        assert not game.is_valid_move(0, 1, 5)

        # Reset
        game.grid[0][1] = 0

        # Same column - placing another 5 should be invalid
        game.grid[1][0] = 5
        assert not game.is_valid_move(1, 0, 5)

        # Reset
        game.grid[1][0] = 0

        # Same 3x3 box - placing another 5 should be invalid
        game.grid[1][1] = 5
        assert not game.is_valid_move(1, 1, 5)

    def test_place_number(self):
        """Test placing numbers on the grid."""
        game = SudokuGame()
        game.generate_puzzle()

        # Find an empty cell and try placing the correct number
        # Retry if the generated puzzle has conflicts
        success = False
        for r in range(9):
            for c in range(9):
                if game.grid[r][c] == 0:
                    correct_num = game.solution[r][c]
                    result, msg = game.place_number(r + 1, c + 1, correct_num)
                    if result:
                        success = True
                        assert game.grid[r][c] == correct_num
                        assert game.moves_made == 1
                        return

        # Should have found at least one valid placement
        assert success, "Could not place any number in the puzzle"

    def test_place_number_on_initial_cell(self):
        """Test that you cannot modify initial puzzle cells."""
        game = SudokuGame()
        game.generate_puzzle()

        # Find an initial cell (non-zero)
        initial_row, initial_col = None, None
        for r in range(9):
            for c in range(9):
                if game.initial_grid[r][c] != 0:
                    initial_row, initial_col = r, c
                    break
            if initial_row is not None:
                break

        # Try to modify it
        success, msg = game.place_number(initial_row + 1, initial_col + 1, 5)
        assert not success
        assert "Cannot modify initial puzzle cells" in msg

    def test_clear_cell(self):
        """Test clearing a cell."""
        game = SudokuGame()
        game.generate_puzzle()

        # Find an empty cell and place a number
        for r in range(9):
            for c in range(9):
                if game.grid[r][c] == 0:
                    correct_num = game.solution[r][c]
                    game.place_number(r + 1, c + 1, correct_num)

                    # Now clear it
                    success, msg = game.place_number(r + 1, c + 1, 0)
                    assert success
                    assert game.grid[r][c] == 0
                    return

    def test_invalid_coordinates(self):
        """Test placing with invalid coordinates."""
        game = SudokuGame()
        game.generate_puzzle()

        # Out of bounds
        success, msg = game.place_number(0, 5, 5)
        assert not success

        success, msg = game.place_number(10, 5, 5)
        assert not success

        success, msg = game.place_number(5, 10, 5)
        assert not success

    def test_invalid_number(self):
        """Test placing invalid numbers."""
        game = SudokuGame()
        game.generate_puzzle()

        # Find an empty cell
        for r in range(9):
            for c in range(9):
                if game.grid[r][c] == 0:
                    # Try placing invalid numbers
                    success, msg = game.place_number(r + 1, c + 1, 10)
                    assert not success

                    success, msg = game.place_number(r + 1, c + 1, -1)
                    assert not success
                    return

    def test_is_complete(self):
        """Test puzzle completion check."""
        game = SudokuGame()
        game.generate_puzzle()

        # Incomplete puzzle
        assert not game.is_complete()

        # Complete the puzzle with the solution
        game.grid = [row[:] for row in game.solution]
        assert game.is_complete()

    def test_get_hint(self):
        """Test hint generation."""
        game = SudokuGame()
        game.generate_puzzle()

        # Should get a hint
        hint = game.get_hint()
        assert hint is not None

        row, col, num = hint
        # Check hint is valid (1-indexed)
        assert 1 <= row <= 9
        assert 1 <= col <= 9
        assert 1 <= num <= 9

        # Check hint is correct
        assert game.solution[row - 1][col - 1] == num

    def test_get_hint_on_complete_puzzle(self):
        """Test hint when puzzle is complete."""
        game = SudokuGame()
        game.generate_puzzle()
        game.grid = [row[:] for row in game.solution]

        hint = game.get_hint()
        assert hint is None

    def test_solve(self):
        """Test the solve method."""
        game = SudokuGame()
        game.grid = [[0 for _ in range(9)] for _ in range(9)]

        # Fill diagonal boxes
        for box in range(3):
            nums = list(range(1, 10))
            for i in range(3):
                for j in range(3):
                    game.grid[box * 3 + i][box * 3 + j] = nums[i * 3 + j]

        # Solve it
        test_grid = [row[:] for row in game.grid]
        result = game.solve(test_grid)

        assert result is True
        # Check solution is complete
        assert all(cell != 0 for row in test_grid for cell in row)


class TestSudokuGameIntegration:
    """Integration tests for complete game workflows."""

    def test_full_game_flow(self):
        """Test a complete game from start to finish."""
        game = SudokuGame(difficulty="easy")
        game.generate_puzzle()

        # Track initial state
        initial_empty = sum(1 for row in game.grid for cell in row if cell == 0)
        assert initial_empty > 0

        # Fill some cells from the solution directly
        cells_filled = 0
        for r in range(9):
            for c in range(9):
                if game.grid[r][c] == 0 and cells_filled < 5:
                    correct_num = game.solution[r][c]
                    success, msg = game.place_number(r + 1, c + 1, correct_num)
                    if success:
                        cells_filled += 1

        # Check we made progress
        assert game.moves_made == 5

        # Complete the puzzle
        game.grid = [row[:] for row in game.solution]
        assert game.is_complete()

    def test_invalid_move_sequence(self):
        """Test that invalid moves don't change state."""
        game = SudokuGame()
        game.generate_puzzle()

        initial_state = [row[:] for row in game.grid]
        initial_moves = game.moves_made

        # Try an invalid move (out of bounds)
        success, _ = game.place_number(10, 10, 5)
        assert not success

        # State should be unchanged
        assert game.grid == initial_state
        assert game.moves_made == initial_moves


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
