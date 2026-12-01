// SPDX-License-Identifier: MIT
// Muse AI Token (MAT) — BEP-20 token for BNB Smart Chain (mainnet)
// Initial supply: 30,000,000,000 MAT (18 decimals), all minted to the deployer.
// Owner functions: mint more tokens, pause/unpause transfers, transfer ownership,
// renounce ownership (gives up control forever — for trust, only when you are sure).
// Standard BEP-20 / ERC-20 interface.

pragma solidity ^0.8.20;

contract MuseAIToken {
    string public name = "Muse AI Token";
    string public symbol = "MAT";
    uint8 public decimals = 18;
    uint256 public totalSupply = 30_000_000_000 * 10 ** 18;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    address public owner;
    bool public paused;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "MAT: caller is not the owner");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "MAT: token transfers are paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        balanceOf[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
        emit OwnershipTransferred(address(0), msg.sender);
    }

    // ---- BEP-20 core ----

    function transfer(address to, uint256 value) public whenNotPaused returns (bool) {
        require(to != address(0), "BEP20: transfer to the zero address");
        require(balanceOf[msg.sender] >= value, "BEP20: transfer amount exceeds balance");
        unchecked {
            balanceOf[msg.sender] -= value;
            balanceOf[to] += value;
        }
        emit Transfer(msg.sender, to, value);
        return true;
    }

    function approve(address spender, uint256 value) public returns (bool) {
        require(spender != address(0), "BEP20: approve to the zero address");
        allowance[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value) public whenNotPaused returns (bool) {
        require(from != address(0), "BEP20: transfer from the zero address");
        require(to != address(0), "BEP20: transfer to the zero address");
        require(balanceOf[from] >= value, "BEP20: transfer amount exceeds balance");
        require(allowance[from][msg.sender] >= value, "BEP20: transfer amount exceeds allowance");
        unchecked {
            balanceOf[from] -= value;
            balanceOf[to] += value;
            allowance[from][msg.sender] -= value;
        }
        emit Transfer(from, to, value);
        return true;
    }

    function burn(uint256 value) public whenNotPaused returns (bool) {
        require(balanceOf[msg.sender] >= value, "BEP20: burn amount exceeds balance");
        unchecked {
            balanceOf[msg.sender] -= value;
            totalSupply -= value;
        }
        emit Transfer(msg.sender, address(0), value);
        return true;
    }

    // ---- Owner functions ----

    // Mint new MAT to any address. Only the owner can call this.
    // NOTE: this means total supply can grow beyond the initial 30B.
    function mint(address to, uint256 amount) public onlyOwner {
        require(to != address(0), "MAT: mint to the zero address");
        totalSupply += amount;
        unchecked {
            balanceOf[to] += amount;
        }
        emit Transfer(address(0), to, amount);
    }

    // Stop all transfers (emergency). Only the owner can call this.
    function pause() public onlyOwner {
        require(!paused, "MAT: already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    // Resume transfers. Only the owner can call this.
    function unpause() public onlyOwner {
        require(paused, "MAT: not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    // Hand ownership to another wallet. Only the owner can call this.
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "MAT: new owner is the zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    // Give up ownership forever. After this, mint/pause can never be used again.
    // Only call this when you are 100% sure.
    function renounceOwnership() public onlyOwner {
        emit OwnershipTransferred(owner, address(0));
        owner = address(0);
    }
}
