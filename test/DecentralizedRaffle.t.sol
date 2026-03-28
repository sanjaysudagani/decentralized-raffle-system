// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {DecentralizedRaffle} from "../src/DecentralizedRaffle.sol";
import {TestBase} from "./TestBase.sol";

contract DecentralizedRaffleTest is TestBase {
    DecentralizedRaffle internal raffle;

    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal carol = address(0xCA01);

    function setUp() public {
        raffle = new DecentralizedRaffle(1 ether, 3);
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
        vm.deal(carol, 10 ether);
    }

    function testPlayersCanEnterOnlyOnce() public {
        vm.prank(alice);
        raffle.enter{value: 1 ether}();

        vm.expectRevert(DecentralizedRaffle.DuplicateEntry.selector);
        vm.prank(alice);
        raffle.enter{value: 1 ether}();
    }

    function testWinnerCanWithdrawPrize() public {
        vm.prank(alice);
        raffle.enter{value: 1 ether}();
        vm.prank(bob);
        raffle.enter{value: 1 ether}();
        vm.prank(carol);
        raffle.enter{value: 1 ether}();

        raffle.closeRound();
        address winner = raffle.drawWinner(777);

        assertTrue(winner == alice || winner == bob || winner == carol);
        assertEq(raffle.pendingWithdrawals(winner), 3 ether);

        uint256 balanceBefore = winner.balance;
        vm.prank(winner);
        raffle.withdraw();

        assertEq(winner.balance, balanceBefore + 3 ether);
        assertEq(raffle.pendingWithdrawals(winner), 0);
    }

    function testOperatorCanCancelAndRefundPlayers() public {
        vm.prank(alice);
        raffle.enter{value: 1 ether}();
        vm.prank(bob);
        raffle.enter{value: 1 ether}();

        raffle.cancelRound();

        assertEq(raffle.pendingWithdrawals(alice), 1 ether);
        assertEq(raffle.pendingWithdrawals(bob), 1 ether);
    }

    function testNextRoundStartsCleanlyAfterSettlement() public {
        vm.prank(alice);
        raffle.enter{value: 1 ether}();
        vm.prank(bob);
        raffle.enter{value: 1 ether}();

        raffle.cancelRound();
        raffle.startNextRound();

        (
            DecentralizedRaffle.RoundStatus status,
            uint64 maxPlayers,
            uint64 playerCount,
            uint256 entryFee,
            uint256 prizePool,
            address winner
        ) = raffle.rounds(2);

        assertEq(uint256(status), uint256(DecentralizedRaffle.RoundStatus.Open));
        assertEq(uint256(maxPlayers), 3);
        assertEq(uint256(playerCount), 0);
        assertEq(entryFee, 1 ether);
        assertEq(prizePool, 0);
        assertEq(winner, address(0));
    }
}
