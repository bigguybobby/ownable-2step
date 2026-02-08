// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Ownable2Step.sol";

contract Ownable2StepTest is Test {
    Ownable2Step o;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        o = new Ownable2Step();
    }

    function test_constructor() public view {
        assertEq(o.owner(), address(this));
        assertEq(o.pendingOwner(), address(0));
    }

    // ─── Transfer ────────────────────────────────────────────────────

    function test_transferOwnership() public {
        o.transferOwnership(alice);
        assertEq(o.pendingOwner(), alice);
        assertEq(o.owner(), address(this)); // not changed yet
    }

    function test_transferOwnership_notOwner() public {
        vm.prank(alice);
        vm.expectRevert("not owner");
        o.transferOwnership(bob);
    }

    function test_transferOwnership_zeroAddress() public {
        vm.expectRevert("zero address");
        o.transferOwnership(address(0));
    }

    function test_transferOwnership_alreadyOwner() public {
        vm.expectRevert("already owner");
        o.transferOwnership(address(this));
    }

    // ─── Accept ──────────────────────────────────────────────────────

    function test_acceptOwnership() public {
        o.transferOwnership(alice);
        vm.prank(alice);
        o.acceptOwnership();

        assertEq(o.owner(), alice);
        assertEq(o.pendingOwner(), address(0));
    }

    function test_acceptOwnership_notPending() public {
        o.transferOwnership(alice);
        vm.prank(bob);
        vm.expectRevert("not pending owner");
        o.acceptOwnership();
    }

    function test_acceptOwnership_noPending() public {
        vm.prank(alice);
        vm.expectRevert("not pending owner");
        o.acceptOwnership();
    }

    // ─── Cancel ──────────────────────────────────────────────────────

    function test_cancelTransfer() public {
        o.transferOwnership(alice);
        o.cancelTransfer();
        assertEq(o.pendingOwner(), address(0));
    }

    function test_cancelTransfer_noPending() public {
        vm.expectRevert("no pending transfer");
        o.cancelTransfer();
    }

    function test_cancelTransfer_notOwner() public {
        o.transferOwnership(alice);
        vm.prank(alice);
        vm.expectRevert("not owner");
        o.cancelTransfer();
    }

    // ─── Renounce ────────────────────────────────────────────────────

    function test_renounceOwnership() public {
        o.renounceOwnership();
        assertEq(o.owner(), address(0));
    }

    function test_renounceOwnership_notOwner() public {
        vm.prank(alice);
        vm.expectRevert("not owner");
        o.renounceOwnership();
    }

    function test_renounceOwnership_pendingExists() public {
        o.transferOwnership(alice);
        vm.expectRevert("pending transfer exists");
        o.renounceOwnership();
    }

    // ─── Full flow ───────────────────────────────────────────────────

    function test_fullFlow_transferTwice() public {
        // Transfer to alice
        o.transferOwnership(alice);
        vm.prank(alice);
        o.acceptOwnership();

        // Alice transfers to bob
        vm.prank(alice);
        o.transferOwnership(bob);
        vm.prank(bob);
        o.acceptOwnership();

        assertEq(o.owner(), bob);
    }

    function test_overridePending() public {
        o.transferOwnership(alice);
        o.transferOwnership(bob); // override
        assertEq(o.pendingOwner(), bob);

        vm.prank(alice);
        vm.expectRevert("not pending owner");
        o.acceptOwnership();

        vm.prank(bob);
        o.acceptOwnership();
        assertEq(o.owner(), bob);
    }
}
