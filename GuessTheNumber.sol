// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract GuessTheNumber {
    address public owner;
    uint8 private secretNumber;
    bool public gameActive;
    uint public minBet;
    address payable public winner;

    constructor(uint _minBet) {
        owner = msg.sender;
        minBet = _minBet;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this.");
        _;
    }

    modifier isGameActive() {
        require(gameActive, "Game is not active.");
        _;
    }

    event GuessMade(address player, uint8 guess);
    event GameWon(address winner, uint amount);
    event GameReset();

    // Owner sets a number (0–255)
    function startGame(uint8 _number) external onlyOwner {
        require(!gameActive, "Game already active.");
        require(_number <= 255, "Number must be between 0-255");
        secretNumber = _number;
        gameActive = true;
        winner = payable(address(0));
    }

    // Player guesses and sends ETH
    function guess(uint8 _guess) external payable isGameActive {
        require(msg.value >= minBet, "Bet too low.");
        require(winner == address(0), "Game already won.");

        emit GuessMade(msg.sender, _guess);

        if (_guess == secretNumber) {
            winner = payable(msg.sender);
            uint prize = address(this).balance;
            (bool sent, ) = winner.call{value: prize}("");
            require(sent, "Failed to send Ether.");
            gameActive = false;
            emit GameWon(winner, prize);
        }
    }

    function resetGame() external onlyOwner {
        require(!gameActive || winner != address(0), "Can't reset during an active game.");
        secretNumber = 0;
        gameActive = false;
        winner = payable(address(0));
        emit GameReset();
    }

    function getContractBalance() public view returns (uint) {
        return address(this).balance;
    }
}
