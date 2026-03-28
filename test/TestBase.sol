// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface Vm {
    function prank(address) external;
    function deal(address who, uint256 newBalance) external;
    function expectRevert(bytes4 revertData) external;
}

abstract contract TestBase {
    Vm internal constant vm =
        Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function assertTrue(bool condition) internal pure {
        require(condition, "assert true failed");
    }

    function assertEq(uint256 left, uint256 right) internal pure {
        require(left == right, "assert uint256 eq failed");
    }

    function assertEq(uint64 left, uint64 right) internal pure {
        require(left == right, "assert uint64 eq failed");
    }

    function assertEq(address left, address right) internal pure {
        require(left == right, "assert address eq failed");
    }
}

