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
        // TODO 2: 호출자의 초대 여부 검사
        require(invited[msg.sender], unicode"초대되지 않음");
        // TODO 3: 호출자의 과거 발급 여부 검사
        require(!hasClaimed[msg.sender], unicode"발급 기록 존재");
        // TODO 4: 호출자의 발급 이력 갱신 (발급 전에 갱신해야 재진입으로 중복 발급 불가)
        hasClaimed[msg.sender] = true;
        // TODO 5: 발급할 NFT의 식별자 설정 및 갱신
        uint tokenId = nextTokenId++;
        // TODO 6: 호출자에게 NFT 발급
        _safeMint(msg.sender, tokenId);
    }
}