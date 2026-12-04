// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {ERC20} from "@openzeppelin/contracts@5.6.1/token/ERC20/ERC20.sol";

// _mint로 토큰 발행, _burn으로 소각
contract MyToken is ERC20 {
	constructor() ERC20("HallymLab Token", "HLAB") {
		_mint(msg.sender, 100 * 10 ** decimals());
	}
}
