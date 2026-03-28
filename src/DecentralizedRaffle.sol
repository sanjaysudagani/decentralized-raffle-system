// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract DecentralizedRaffle {
    enum RoundStatus {
        Open,
        Closed,
        Drawn,
        Cancelled
    }

    struct Round {
        RoundStatus status;
        uint64 maxPlayers;
        uint64 playerCount;
        uint256 entryFee;
        uint256 prizePool;
        address winner;
    }

    error OnlyOperator();
    error RoundNotOpen();
    error InvalidEntryFee();
    error DuplicateEntry();
    error RoundFull();
    error NotEnoughPlayers();
    error RoundNotClosed();
    error RoundNotSettled();
    error RoundCannotBeCancelled();
    error NothingToWithdraw();
    error TransferFailed();

    event Entered(uint256 indexed roundId, address indexed player, uint256 amount);
    event RoundClosed(uint256 indexed roundId);
    event WinnerDrawn(uint256 indexed roundId, address indexed winner, uint256 prize);
    event RoundCancelled(uint256 indexed roundId);
    event Withdrawal(address indexed account, uint256 amount);
    event NextRoundStarted(uint256 indexed roundId);

    address public immutable operator;
    uint256 public currentRoundId;

    mapping(uint256 => Round) public rounds;
    mapping(uint256 => address[]) private playersByRound;
    mapping(uint256 => mapping(address => bool)) public hasEntered;
    mapping(address => uint256) public pendingWithdrawals;

    modifier onlyOperator() {
        if (msg.sender != operator) revert OnlyOperator();
        _;
    }

    constructor(uint256 entryFee_, uint64 maxPlayers_) {
        require(entryFee_ > 0, "entry fee must be positive");
        require(maxPlayers_ >= 2, "need at least two players");

        operator = msg.sender;
        currentRoundId = 1;
        rounds[currentRoundId] = Round({
            status: RoundStatus.Open,
            maxPlayers: maxPlayers_,
            playerCount: 0,
            entryFee: entryFee_,
            prizePool: 0,
            winner: address(0)
        });
    }

    function enter() external payable {
        Round storage round = rounds[currentRoundId];
        if (round.status != RoundStatus.Open) revert RoundNotOpen();
        if (msg.value != round.entryFee) revert InvalidEntryFee();
        if (hasEntered[currentRoundId][msg.sender]) revert DuplicateEntry();
        if (round.playerCount >= round.maxPlayers) revert RoundFull();

        hasEntered[currentRoundId][msg.sender] = true;
        playersByRound[currentRoundId].push(msg.sender);
        round.playerCount += 1;
        round.prizePool += msg.value;

        emit Entered(currentRoundId, msg.sender, msg.value);
    }

    function closeRound() external onlyOperator {
        Round storage round = rounds[currentRoundId];
        if (round.status != RoundStatus.Open) revert RoundNotOpen();
        if (round.playerCount < 2) revert NotEnoughPlayers();

        round.status = RoundStatus.Closed;
        emit RoundClosed(currentRoundId);
    }

    function drawWinner(uint256 seed) external onlyOperator returns (address winner) {
        Round storage round = rounds[currentRoundId];
        if (round.status != RoundStatus.Closed) revert RoundNotClosed();

        uint256 winnerIndex = uint256(
            keccak256(
                abi.encode(seed, block.prevrandao, currentRoundId, round.playerCount, round.prizePool)
            )
        ) % round.playerCount;

        winner = playersByRound[currentRoundId][winnerIndex];
        round.status = RoundStatus.Drawn;
        round.winner = winner;
        pendingWithdrawals[winner] += round.prizePool;
        round.prizePool = 0;

        emit WinnerDrawn(currentRoundId, winner, pendingWithdrawals[winner]);
    }

    function cancelRound() external onlyOperator {
        Round storage round = rounds[currentRoundId];
        if (round.status != RoundStatus.Open && round.status != RoundStatus.Closed) {
            revert RoundCannotBeCancelled();
        }

        round.status = RoundStatus.Cancelled;
        uint256 playerCount = playersByRound[currentRoundId].length;
        for (uint256 i = 0; i < playerCount; i++) {
            address player = playersByRound[currentRoundId][i];
            pendingWithdrawals[player] += round.entryFee;
        }
        round.prizePool = 0;

        emit RoundCancelled(currentRoundId);
    }

    function withdraw() external {
        uint256 amount = pendingWithdrawals[msg.sender];
        if (amount == 0) revert NothingToWithdraw();

        pendingWithdrawals[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        emit Withdrawal(msg.sender, amount);
    }

    function startNextRound() external onlyOperator {
        Round storage round = rounds[currentRoundId];
        if (round.status != RoundStatus.Drawn && round.status != RoundStatus.Cancelled) {
            revert RoundNotSettled();
        }

        uint64 maxPlayers = round.maxPlayers;
        uint256 entryFee = round.entryFee;
        currentRoundId += 1;

        rounds[currentRoundId] = Round({
            status: RoundStatus.Open,
            maxPlayers: maxPlayers,
            playerCount: 0,
            entryFee: entryFee,
            prizePool: 0,
            winner: address(0)
        });

        emit NextRoundStarted(currentRoundId);
    }

    function playersForRound(uint256 roundId) external view returns (address[] memory) {
        return playersByRound[roundId];
    }
}

