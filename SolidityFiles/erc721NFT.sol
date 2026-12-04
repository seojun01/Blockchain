// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts@5.6.1/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts@5.6.1/access/Ownable.sol";

contract BasicTicket is ERC721, Ownable {
    uint private nextTokenId = 1;
    
    constructor() ERC721("Hallym Event Ticket", "HET") Ownable(msg.sender) {}

    function mintTicket(address to) external onlyOwner {
        uint tokenId = nextTokenId;
        nextTokenId++;
        _safeMint(to, tokenId);
    }
}

// contract NoNFTReceiver {}

// import {IERC721Receiver} from "@openzeppelin/contracts@5.6.1/token/ERC721/IERC721Receiver.sol";
// contract ReceiverwithCallback is IERC721Receiver {
//     function onERC721Received(address, address, uint, bytes calldata) external pure override returns(bytes4) {
//         return IERC721Receiver.onERC721Received.selector;
//     }
// }