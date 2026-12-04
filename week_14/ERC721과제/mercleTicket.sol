// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts@5.6.1/token/ERC721/ERC721.sol";
import {MerkleProof} from "@openzeppelin/contracts@5.6.1/utils/cryptography/MerkleProof.sol";

interface IMerkleGenerator {
	function getRoot(address a, address b, address c, address d) external pure returns(bytes32);
}

contract MerkleTicket is ERC721 {
	bytes32 public immutable merkleRoot;
	mapping(address => bool) public hasClaimed;
	uint256 private nextTokenId = 1;

	constructor(address generator, address[4] memory accounts) ERC721("Hallym Merkle Ticket", "HMTK") {
		// TODO 1. generator 주소의 컨트랙트에서 getRoot()를 호출
		// accounts의 주소 4개를 순서대로 전달하고 반환된 루트를 merkleRoot에 저장
		merkleRoot = IMerkleGenerator(generator).getRoot(accounts[0], accounts[1], accounts[2], accounts[3]);

	}

	function claimTicket(bytes32[] calldata proof) external {
		bytes32 leaf = keccak256(abi.encodePacked(msg.sender));
		// TODO 2. MerkleProof.verify를 사용해 proof, merkleRoot, leaf로 머클 증명을 검증
		// 검증에 실패하면 호출을 되돌린다
		require(MerkleProof.verify(proof, merkleRoot, leaf), unicode"머클 증명 실패");
		// TODO 3. 이미 입장권을 발급받은 주소의 요청을 거부
		require(!hasClaimed[msg.sender], unicode"이미 발급 받음");
		// TODO 4. _safeMint()를 호출하기 전에 호출자의 발급 이력을 기록
		hasClaimed[msg.sender] = true;

		uint tokenId = nextTokenId++;
		_safeMint(msg.sender, tokenId);
	}
}
