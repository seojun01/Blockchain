// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

contract VulnerableBank {
	mapping(address => uint) public balances;

	function deposit() external payable {
		balances[msg.sender] += msg.value;
	}

	function withdraw() external {
		uint amount = balances[msg.sender];
		require(amount > 0, "No Amount");

		// Vulnerable Point
		(bool ok, ) = msg.sender.call{value: amount}("");
		require(ok, "Transfer Failed");

		balances[msg.sender] = 0;
	}
}

// Checks-Effects-Interactopms
contract CEIBank {
	mapping(address => uint) public balances;

	function deposit() external payable {
		balances[msg.sender] += msg.value;
	}

	function withdraw() external {
		uint amount = balances[msg.sender];
		
		// Check
		require(amount > 0, "No Amount");

		// Effects
		balances[msg.sender] = 0;

		// Interactions
		(bool ok, ) = msg.sender.call{value: amount, gas: 2000}("");
		require(ok, "Transfer Failed");
	}
}

// Mutex Lock
// Locking Contract while Runtime
contract Mutex {
	bool private locked;

	modifier nonReentrant() {
		require(!locked, "Reentrant");
		locked = true;
		_;
		locked = false;
	}
}

contract BankwithMutex is Mutex {
	mapping(address => uint) public balances;

	function deposit() external payable {
		balances[msg.sender] += msg.value;
	}

	function withdraw() external nonReentrant {
		uint amount = balances[msg.sender];
		require(amount > 0, "No Amount");

		(bool ok, ) = msg.sender.call{value: amount, gas: 2000}("");
		require(ok, "Transfer Failed");

		balances[msg.sender] = 0;
	}
}

// OpenZeppelin Lib
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract SafeBank is ReentrancyGuard {
	function withdraw() external nonReentrant {
		// Safe for Reentrancy
	}
}

import "@openzeppelin/contracts/utils/Pausable.sol";

contract PausableBank is Pausable {
	function pause() external {
		_pause(); // with onlyOwner
	}

	function withdraw() external whenNotPaused {
		// Run func when not Paused
	}
}
