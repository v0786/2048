# 2048 Web App - Project Context

## Project Name
2048 Web Game

## Project Type
Web-based single-player game

## Target Platform
Desktop and mobile browsers (fully responsive)

## Technologies Used
- **Frontend:** HTML, CSS, JavaScript
- **Optional Enhancements:** Local storage for high scores, animations with CSS/JS

## Project Overview
The 2048 Web Game is a recreation of the popular sliding tile puzzle game “2048.”  
The player combines tiles of the same value to reach the goal tile (2048) by sliding tiles in four directions. The game ends when no moves are possible.

## Objectives
1. Create a lightweight, browser-based game.
2. Ensure smooth user interactions via keyboard or swipe gestures.
3. Include visually appealing interface with color-coded tiles.
4. Maintain high scores and allow restarting the game.
5. Make code modular for future enhancements (animations, themes, sound effects).

## Features
- **Game Grid:** 4x4 grid (16 cells)
- **Tile Mechanics:** Combine same-value tiles and add new tiles (2 or 4) after each move
- **Controls:** Arrow keys (Up, Down, Left, Right); optional swipe gestures on mobile
- **Scoring:** Score increases when tiles merge; optional best score saved in localStorage
- **Restart Button:** Reset the game at any time
- **Visuals:** Color-coded tiles with smooth transitions

## Technical Breakdown
- **HTML:** Structure grid, controls, and display score/restart button
- **CSS:** Style grid and tiles, responsive design for mobile
- **JavaScript:**  
  - Game state stored in a 1D array of 16 elements  
  - Movement logic: left, right, up, down  
  - Tile merging and new tile generation  
  - Dynamic DOM updates  
  - Optional: save high scores in localStorage

## Future Enhancements
1. Undo move feature
2. Smooth animations for tile movements
3. Theme customization (dark mode, material design, etc.)
4. Leaderboard integration (with backend)
5. Mobile touch swipe support

## Development Roadmap
1. Set up project structure: `index.html`, `style.css`, `script.js`
2. Implement basic 4x4 grid layout in HTML
3. Style grid and tiles using CSS
4. Implement game logic: tile movement, merging, new tiles
5. Connect JS logic to DOM updates
6. Add restart functionality
7. Test game on desktop and mobile browsers
8. Optional: add high score tracking in localStorage
9. Optional: enhance UI with animations or themes

## How to Run

1. **Download or clone the project files** (`index.html`, `style.css`, `script.js`) into a folder (e.g., `e:\2048`).
2. **Open `index.html` in any modern web browser** (Chrome, Firefox, Edge, Safari).
3. **Play the game!**  
   - Use arrow keys or on-screen buttons to move tiles.
   - On mobile, swipe on the grid to move tiles.
   - Press "Restart" to reset the game.

No server or installation is required.  
All features work offline in the browser.
