// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

// Owner Address Management Contract
contract Owned {
    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, unicode"권한없음");
        _;
    }

    constructor() {
        owner = msg.sender;
    }
}

contract Members is Owned {
    // Members struct
    struct GradeStatus {
        string grade;  // 등급
        uint times;  // 거래 횟수
        uint sum;  // 거래 금액
        uint rate;  // 캐시백 비율(%)
    }

    // History struct
    struct MemberHistory {
        uint times;
        uint sum;
        uint statusIndex;
    }

    address public hallymToken;
    GradeStatus[] public status;
    mapping(address => MemberHistory) public tradingHistory;

    modifier onlyToken() {
        require(msg.sender == hallymToken);
        _;
    }

    // Push New Grade
    function pushStatus(string calldata _grade, uint _times, uint _sum, uint _rate) external onlyOwner {
        status.push(GradeStatus({
            grade: _grade,
            times: _times,
            sum: _sum,
            rate: _rate
        }));
    }

    // Edit Grade
    function editStatus(uint index, string calldata _grade, uint _times, uint _sum, uint _rate) external onlyOwner {
        if(index < status.length) {
            status[index].grade = _grade;
            status[index].times = _times;
            status[index].sum = _sum;
            status[index].rate = _rate;
        }
    }

    // Update History
    function updateHistory(address member, uint amount) external onlyToken {
        tradingHistory[member].times++;
        tradingHistory[member].sum += amount;

        uint index;
        for(uint i = 0; i < status.length; i++) {
            if(tradingHistory[member].times >= status[i].times && tradingHistory[member].sum >= status[i].sum) {
                index = i;
            }
        }
    }

    // Get Cashback Rate
    function getCashbackRate(address member) external view returns(uint) {
        if(status.length == 0) return 0;
        return status[tradingHistory[member].statusIndex].rate;
    }
}

contract HallymToken is Owned {
    string public name;  // Token Name
    string public symbol;  // Token Symbol
    uint8 public decimals;  // Token
    uint public totalSupply;  // 소수점 이하 자릿수

    // Member variable
    Members public members;
    
    mapping(address => uint) public balanceOf;  // Address : uint Mapping
    mapping(address => bool) public blackList;  // Address : bool Mapping(Blacklist)
    mapping(address => uint) public cashbackRate;  // Address : uint Mapping(Cachback Rate)

    event Transfer(address from, address to, uint amount);  // Transfer Log
    event SetCashback(address addr, uint rate);  // Set Cashback Log
    event Cashback(address from, address to, uint256 amount);  // Cashbacked Log
    
    // For Blacklist
    event Blacklisted(address target);
    event DeleteFromBlacklist(address target);
    
    // Token Initialization
    constructor(uint supply, string memory _name, string memory _symbol, uint8 _decimals) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        totalSupply = supply * 10 ** _decimals;
        balanceOf[msg.sender] = totalSupply;
        owner = msg.sender;  // owner address
    }

    // Transfer Function
    function transfer(address to, uint amount) external virtual {
        // Check Amount Logic
        require(balanceOf[msg.sender] >= amount, unicode"잔액부족");
        require(balanceOf[to] + amount >= balanceOf[to], unicode"부정송금");

        // Check Blacklist Logic
        require(blackList[msg.sender] == false, unicode"보내는 주소 블랙리스트");
        require(blackList[to] == false, unicode"받는 주소 블랙리스트");

        // Cashback Logic
        uint cashback = 0;
        if(address(members) != address(0)) {
            uint rate = members.getCashbackRate(msg.sender);
            cashback = (amount * rate) / 100;
            members.updateHistory(msg.sender, amount);
        }

        uint payout = amount - cashback;

        // Transfer Logic
        balanceOf[msg.sender] -= payout;
        balanceOf[to] += payout;

        emit Transfer(msg.sender, to, payout);
        emit Cashback(msg.sender, to, cashback);
    }

    // Blacklist Function
    function blacklisting(address addr) external onlyOwner {
        blackList[addr] = true;
        emit Blacklisted(addr);
    }

    function deleteFromBlacklist(address addr) external onlyOwner {
        blackList[addr] = false;
        emit DeleteFromBlacklist(addr);
    }

    // Cashback Function
    function setCashbackRate(uint rate) external {
        if(rate > 100) rate = 100;  // If cashback rate is more than 100, set cashback rate 100
        cashbackRate[msg.sender] = rate;
        emit SetCashback(msg.sender, rate);
    }

    // Set Member Contract
    function setMembers(Members _members) external onlyOwner {
        members = _members;
    }
}