// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24; // @5.6.1과 호환

import {ERC721} from "@openzeppelin/contracts@5.6.1/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts@5.6.1/access/Ownable.sol";

contract BasicToken is ERC721, Ownable {
	uint private nextTokenId = 1;

	constructor() ERC721("Hallym Event Ticket", "HET") Ownable(msg.sender) {}

	function _mintTicket(address to) external onlyOwner {
		uint tokenId = nextTokenId;
		nextTokenId++;
		_safeMint(to, tokenId);
	}
}
