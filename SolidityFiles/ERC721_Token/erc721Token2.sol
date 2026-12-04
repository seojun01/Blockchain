// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts@5.6.1/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts@5.6.1/access/Ownable.sol";

contract MappingTicket is ERC721, Ownable {
	uint private nextTokenId = 1;

	mapping(address => bool) public invited;
	mapping(address => bool) public hasClaimed;

	constructor() ERC721("Hallym Event Ticket", "HET") Ownable(msg.sender) {}

	function invite(address account) external onlyOwner {
		invited[account] = true;
	}

	function claimTicket() external {
		require(invited[msg.sender] == true, unicode"초대되지 않음");
		require(hasClaimed[msg.sender] == true, unicode"이미 발급됨");
		hasClaimed[msg.sender] = true;
		uint tokenId = nextTokenId++;
		_safeMint(msg.sender, tokenId);
	}
}
