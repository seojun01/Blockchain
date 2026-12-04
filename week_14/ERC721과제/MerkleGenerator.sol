// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract MerkleGenerator {
    function getLeaf(address account) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(account));
    }

    function hashPair(bytes32 a, bytes32 b) internal pure returns (bytes32) {
        if (a < b) return keccak256(abi.encodePacked(a, b));
        else return keccak256(abi.encodePacked(b, a));
    }

    function getRoot(address acc1, address acc2, address acc3, address acc4) public pure returns (bytes32) {
        bytes32 h12 = hashPair(getLeaf(acc1), getLeaf(acc2));
        bytes32 h34 = hashPair(getLeaf(acc3), getLeaf(acc4));
        return hashPair(h12, h34);
    }

    function getProof(address[4] calldata accounts, uint index) public pure returns (bytes32[] memory) {
        require(index < 4, unicode"인덱스 오류");
        bytes32[4] memory leaves;
        for (uint i = 0; i < 4; i++) leaves[i] = getLeaf(accounts[i]);

        bytes32[] memory proof = new bytes32[](2);
        if (index == 0)      { proof[0] = leaves[1]; proof[1] = hashPair(leaves[2], leaves[3]); }
        else if (index == 1) { proof[0] = leaves[0]; proof[1] = hashPair(leaves[2], leaves[3]); }
        else if (index == 2) { proof[0] = leaves[3]; proof[1] = hashPair(leaves[0], leaves[1]); }
        else                 { proof[0] = leaves[2]; proof[1] = hashPair(leaves[0], leaves[1]); }
        return proof;
    }
}
