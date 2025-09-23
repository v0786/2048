const gridSize = 4;
let grid = Array(gridSize * gridSize).fill(0);
let score = 0;

const gridContainer = document.getElementById('grid-container');
const scoreSpan = document.getElementById('score');
const restartBtn = document.getElementById('restart');

let prevGrid = null;
let newTileIndexes = [];
let movedTileIndexes = [];

function getEmptyCells() {
    return grid.map((v, i) => v === 0 ? i : null).filter(i => i !== null);
}

function addRandomTile() {
    const empty = getEmptyCells();
    if (empty.length === 0) return;
    const idx = empty[Math.floor(Math.random() * empty.length)];
    grid[idx] = Math.random() < 0.9 ? 2 : 4;
    newTileIndexes = [idx]; // Only the latest new tile gets popup
}

function drawGrid() {
    gridContainer.innerHTML = '';
    for (let i = 0; i < grid.length; i++) {
        const value = grid[i];
        const tile = document.createElement('div');
        tile.className = 'tile';
        tile.dataset.value = value;
        tile.textContent = value > 0 ? value : '';

        // New tile popup effect
        if (newTileIndexes.includes(i)) {
            tile.classList.add('new');
        }

        // Slide effect for moved tiles (not for new tiles)
        if (movedTileIndexes.includes(i) && !newTileIndexes.includes(i)) {
            const from = movedTileIndexes[i];
            let dx = 0, dy = 0;
            if (from !== undefined) {
                dx = (from % gridSize - i % gridSize) * 90;
                dy = (Math.floor(from / gridSize) - Math.floor(i / gridSize)) * 90;
            }
            tile.classList.add('moved');
            tile.style.setProperty('--dx', dx + 'px');
            tile.style.setProperty('--dy', dy + 'px');
        }

        gridContainer.appendChild(tile);
    }
    scoreSpan.textContent = score;
    newTileIndexes = [];
    movedTileIndexes = [];
    prevGrid = grid.slice();
}

function slide(row) {
    let arr = row.filter(v => v);
    for (let i = 0; i < arr.length - 1; i++) {
        if (arr[i] === arr[i + 1]) {
            arr[i] *= 2;
            score += arr[i];
            arr[i + 1] = 0;
        }
    }
    arr = arr.filter(v => v);
    while (arr.length < gridSize) arr.push(0);
    return arr;
}

function move(direction) {
    let moved = false;
    let newGrid = grid.slice();
    movedTileIndexes = [];

    function getRow(r) {
        return newGrid.slice(r * gridSize, (r + 1) * gridSize);
    }
    function setRow(r, row) {
        for (let c = 0; c < gridSize; c++) {
            newGrid[r * gridSize + c] = row[c];
        }
    }
    function getCol(c) {
        return Array.from({length: gridSize}, (_, r) => newGrid[r * gridSize + c]);
    }
    function setCol(c, col) {
        for (let r = 0; r < gridSize; r++) {
            newGrid[r * gridSize + c] = col[r];
        }
    }

    // Track movement for animation
    let oldGrid = grid.slice();
    let mapMove = Array(gridSize * gridSize).fill(undefined);

    if (direction === 'left') {
        for (let r = 0; r < gridSize; r++) {
            let row = getRow(r);
            let oldRow = oldGrid.slice(r * gridSize, (r + 1) * gridSize);
            let newRow = slide(row);
            for (let c = 0; c < gridSize; c++) {
                if (newRow[c] !== oldRow[c] && newRow[c] !== 0) {
                    let oldIdx = oldRow.indexOf(newRow[c]);
                    if (oldIdx !== -1) mapMove[r * gridSize + c] = r * gridSize + oldIdx;
                }
            }
            if (newRow.some((v, i) => v !== row[i])) moved = true;
            setRow(r, newRow);
        }
    } else if (direction === 'right') {
        for (let r = 0; r < gridSize; r++) {
            let row = getRow(r).reverse();
            let oldRow = oldGrid.slice(r * gridSize, (r + 1) * gridSize).reverse();
            let newRow = slide(row).reverse();
            for (let c = 0; c < gridSize; c++) {
                if (newRow[c] !== oldRow[c] && newRow[c] !== 0) {
                    let oldIdx = oldRow.indexOf(newRow[c]);
                    if (oldIdx !== -1) mapMove[r * gridSize + c] = r * gridSize + (gridSize - 1 - oldIdx);
                }
            }
            if (newRow.some((v, i) => v !== getRow(r)[i])) moved = true;
            setRow(r, newRow);
        }
    } else if (direction === 'up') {
        for (let c = 0; c < gridSize; c++) {
            let col = getCol(c);
            let oldCol = Array.from({length: gridSize}, (_, r) => oldGrid[r * gridSize + c]);
            let newCol = slide(col);
            for (let r = 0; r < gridSize; r++) {
                if (newCol[r] !== oldCol[r] && newCol[r] !== 0) {
                    let oldIdx = oldCol.indexOf(newCol[r]);
                    if (oldIdx !== -1) mapMove[r * gridSize + c] = oldIdx * gridSize + c;
                }
            }
            if (newCol.some((v, i) => v !== col[i])) moved = true;
            setCol(c, newCol);
        }
    } else if (direction === 'down') {
        for (let c = 0; c < gridSize; c++) {
            let col = getCol(c).reverse();
            let oldCol = Array.from({length: gridSize}, (_, r) => oldGrid[r * gridSize + c]).reverse();
            let newCol = slide(col).reverse();
            for (let r = 0; r < gridSize; r++) {
                if (newCol[r] !== oldCol[r] && newCol[r] !== 0) {
                    let oldIdx = oldCol.indexOf(newCol[r]);
                    if (oldIdx !== -1) mapMove[r * gridSize + c] = (gridSize - 1 - oldIdx) * gridSize + c;
                }
            }
            if (newCol.some((v, i) => v !== getCol(c)[i])) moved = true;
            setCol(c, newCol);
        }
    }

    if (moved) {
        prevGrid = grid.slice();
        grid = newGrid;
        movedTileIndexes = mapMove;
        addRandomTile();
        drawGrid();
        if (isGameOver()) alert('Game Over!');
    }
}

function isGameOver() {
    if (getEmptyCells().length > 0) return false;
    for (let r = 0; r < gridSize; r++) {
        for (let c = 0; c < gridSize; c++) {
            let idx = r * gridSize + c;
            let val = grid[idx];
            if (c < gridSize - 1 && val === grid[idx + 1]) return false;
            if (r < gridSize - 1 && val === grid[idx + gridSize]) return false;
        }
    }
    return true;
}

function restartGame() {
    grid = Array(gridSize * gridSize).fill(0);
    score = 0;
    addRandomTile();
    addRandomTile();
    drawGrid();
}

document.addEventListener('keydown', e => {
    if (e.key === 'ArrowLeft') move('left');
    if (e.key === 'ArrowRight') move('right');
    if (e.key === 'ArrowUp') move('up');
    if (e.key === 'ArrowDown') move('down');
});

restartBtn.addEventListener('click', restartGame);

// Mobile swipe support (basic)
let touchStartX = 0, touchStartY = 0;
gridContainer.addEventListener('touchstart', e => {
    if (e.touches.length === 1) {
        touchStartX = e.touches[0].clientX;
        touchStartY = e.touches[0].clientY;
    }
});
gridContainer.addEventListener('touchend', e => {
    if (e.changedTouches.length === 1) {
        let dx = e.changedTouches[0].clientX - touchStartX;
        let dy = e.changedTouches[0].clientY - touchStartY;
        if (Math.abs(dx) > Math.abs(dy)) {
            if (dx > 30) move('right');
            else if (dx < -30) move('left');
        } else {
            if (dy > 30) move('down');
            else if (dy < -30) move('up');
        }
    }
});

restartGame();