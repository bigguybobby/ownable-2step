// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Ownable2Step — Two-step ownership transfer for safer admin handoffs
/// @notice Owner proposes new owner, new owner must accept. Prevents accidental transfers to wrong address.
contract Ownable2Step {
    address public owner;
    address public pendingOwner;

    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    /// @notice Propose a new owner (does not transfer yet)
    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "zero address");
        require(_newOwner != owner, "already owner");
        pendingOwner = _newOwner;
        emit OwnershipTransferStarted(owner, _newOwner);
    }

    /// @notice New owner accepts ownership
    function acceptOwnership() external {
        require(msg.sender == pendingOwner, "not pending owner");
        address prev = owner;
        owner = msg.sender;
        pendingOwner = address(0);
        emit OwnershipTransferred(prev, msg.sender);
    }

    /// @notice Cancel pending transfer
    function cancelTransfer() external onlyOwner {
        require(pendingOwner != address(0), "no pending transfer");
        pendingOwner = address(0);
    }

    /// @notice Renounce ownership (irreversible)
    function renounceOwnership() external onlyOwner {
        require(pendingOwner == address(0), "pending transfer exists");
        address prev = owner;
        owner = address(0);
        emit OwnershipTransferred(prev, address(0));
    }
}
