// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract MerkleGenerator {
	// 주소에 대한 Leaf 생성
	function getLeaf(address account) internal pure returns(bytes32) {
		return keccak256(abi.encodePacked(account));
	}

	// 입력 순서에 상관없이 크기 정렳여 해시 값 계산
	function hashPair(bytes32 a, bytes32 b) internal pure returns(bytes32) {
		if(a< b) return keccak256(abi.encodePacked(a, b));
		else return keccak256(abi.encodePacked(b, a));
	}

	// 특정 계정(index로 지정)에 대한 머클 증명 생성
	function getProof(address[4] calldata accounts, uint index) public pure returns(bytes32[] memory) {
		require(index < 4, "Index Error");

		// 각 계정에 대한 Leaf 생성
		bytes32[4] memory leaves;
		for(uint i = 0; i < 4; i++) {
			leaves[i] = getLeaf(accounts[i]);
		}

		// 머클 증명을 저장할 배열
		bytes32[] memory proof = new bytes32[](2);

		// index에 따라 증명값 설정
		
	}

	// 머클루트 생성
	function getRoot(address acc1, address acc2, address acc3, address acc4) public pure returns(bytes32) {
		byte32 h1 = getLeaf(acc1);
		byte32 h2 = getLeaf(acc2);
		byte32 h3 = getLeaf(acc3);
		byte32 h4 = getLeaf(acc4);

		byte32 h12 = hashPair(h1, h2);
		byte32 h34 = hashPair(h3, h4);

		return hashPair(h12, h34);
	}
}
