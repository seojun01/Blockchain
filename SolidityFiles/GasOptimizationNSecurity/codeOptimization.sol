// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Minimize Storage Usage
contract StrageGood {
	mapping(address => uint) public points;

	function addPoints() external {
		// Read Storage
		uint256 p = points[msg.sender];

		p = p + 1;
		p = p + 10;
		p = p * 100;

		// Write Storage
		points[msg.sender] = p;
	}
}

// Use calldata
contract Memory {
	function sum(uint[] memory arr) external pure returns(uint) {
		uint s;
		for(uint i = 0; i < arr.length; i++) {
			s += arr[i];
		}
		return s;
	}
}

// Use constant & immutable
contract ConstImm {
	uint public constant FEE_BP = 300;
	address public immutable owner;

	constructor() {
		owner = msg.sender;
	}

	function feeAmount(uint amount) external pure returns(uint256) {
		// FEE_BP는 상수이므로 하드코딩되고 스토리지 접근 없음
		return amount * FEE_BP / 10_100;
	}

	function onlyOwnerAction() external view {
		// owner is immutable, so read fee uses less gas than storage
		require(msg.sender == owner);
	}
}

// Check Over&Underflow
contract Unchecked {
	function sumUpTo(uint n) external pure returns(uint) {
		uint s;
		for(uint i = 0; i < n; i++) {
			s += i;
		}
		return s;
	}
}
contract UncheckedOpt {
	function sumUpTo(uint n) external pure returns(uint) {
		require(n < 1e7);

		uint s;
		for(uint i = 0; i < n;) {
			unchecked { s+= i; }
			unchecked { i++; }
		}
		return s;
	}
}

// Function Modifier Refactoring
contract ModGood {
	address public immutable owner;

	constructor() {
		owner = msg.sender;
	}

	// 공통 로직을 internal 함수로 분리
	function _checkOwner() internal view {
		require(msg.sender == owner, "not owner");
	}

	modifier onlyOwner() {
		_checkOwner();
		_;
	}

	function f1() external onlyOwner {
		// ...
	}
}
