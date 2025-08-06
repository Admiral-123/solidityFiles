
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";


contract Vote {

    IERC20 public gldToken;     // declares a variable of type IERC20, which is an interface for interacting with ERC20 tokens


    struct Voter {
        string name;
        uint age;
        uint voterId;
        Gender gender;
        uint voteCandidateId;
        address voterAddress;
    }


    struct Candidate {
        string name;
        string party;
        uint age;
        Gender gender;
        uint candidateId;
        address candidateAddress;
        uint votes;
    }


    address public electionCommission;
    address public winner;
    uint nextVoterId = 1;
    uint nextCandidateId = 1;
    uint startTime;
    uint endTime;
    bool stopVoting;


    mapping(uint => Voter) voterDetails;
    mapping(uint => Candidate) candidateDetails;


    enum VotingStatus {NotStarted, InProgress, Ended}
    enum Gender {NotSpecified, Male, Female, Other}


    

    constructor(address _gldToken) {
        electionCommission=msg.sender;      // msg.sender is a global var which gives the address of sender of contract
        
        
        gldToken= IERC20(_gldToken);        // contract is interacting with erc20 token (provided the address in constructor)

    }


    modifier isVotingOver() {
        require(block.timestamp<=endTime,"voting over");
      _;
    }


    modifier onlyCommissioner() {
        require(msg.sender==electionCommission,"not authorized to call this function");
        _;
    }


    modifier ageCheck(uint _age){
        require(_age>18,"you're not 18");
        _;
    }



    function registerCandidate(
        string calldata _name,      // calldata is used when we dont want to do any change in ref datatype
        string calldata _party,
        uint _age,
        Gender _gender
    ) external ageCheck(_age) {

        require(isCandidateNotRegistered(msg.sender),"you're already registered");
        require(nextCandidateId<5,"candidate registration is full");
        require(msg.sender!=electionCommission,"cant participate you're election comission");


        candidateDetails[nextCandidateId]=Candidate({
            name: _name,
            party: _party,
            age: _age,
            gender: _gender,
            candidateId: nextCandidateId,
            candidateAddress: msg.sender,
            votes: 0});
        nextCandidateId++;
       
    }


    function isCandidateNotRegistered(address _person) internal view returns (bool) {

        for(uint i=1; i<nextCandidateId; i++){
            if(candidateDetails[i].candidateAddress==_person){      // if candidate address from the struct from the mapping is equal to the given person than the output would be false
                return false;
            }
        }

        return true;
           
    }


    function getCandidateList() public view returns (Candidate[] memory) {

        Candidate[] memory CandidateList = new Candidate[](nextCandidateId-1);      // new empty array of length nextCandidateId-1

        for (uint i=1; i<nextCandidateId; i++){

            CandidateList[i-1]=candidateDetails[i];

        }

        return CandidateList;
     
    }


    function isVoterNotRegistered(address _person) internal view returns (bool) {

        for(uint i=1; i<nextVoterId; i++){
            if(voterDetails[i].voterAddress==_person){
                return false;
            }
        }
         return true;
    }


    function registerVoter(
        string calldata _name,
        uint _age,
        Gender _gender
    ) external ageCheck(_age) {


        require(isVoterNotRegistered(msg.sender),"you're already registered");

        voterDetails[nextVoterId]=Voter(_name, _age,nextVoterId, _gender,0/* the voter is registering hasnt voted yet
        so the val here should be 0*/, msg.sender);
        nextVoterId++;
        



    }


    function getVoterList() public view returns (Voter[] memory) {

        Voter[] memory VoterList= new Voter[](nextVoterId-1);

        for(uint i=1;i<nextVoterId;i++){

            VoterList[i-1]=voterDetails[i];

        }

        return VoterList;   
    }


    function castVote(uint _voterId, uint _CandidtateId) external {

        require(gldToken.balanceOf(msg.sender)>0,"not sufficient tokens");      // if you dont have the required amounts of given token u cant vote
        require(voterDetails[_voterId].voteCandidateId==0,"you've already voted");  // to check if person isnt voting twice
        require(voterDetails[_voterId].voterAddress==msg.sender,"you're not authorized"); // to check if voter is the same person as he/she is claiming
        require(_CandidtateId>=1 && _CandidtateId<5,"candidateId not valid");


        voterDetails[_voterId].voteCandidateId= _CandidtateId;  // go in the mapping of voter details fetch the struct of the given voter and assign the candidate id(whom to vote) to the vote Candidateid
        candidateDetails[_CandidtateId].votes++;        // go in the mapping of candidate details fetch the struct of the given candidate and increase the votecount


        
    }


    function setVotingPeriod(uint _startTime, uint _endTime) external onlyCommissioner() {

        // require(_startTime<_endTime,"start time should be smaller");


        // startTime=block.timestamp+_startTime;
        // endTime=block.timestamp+_endTime;

        require(_endTime>=3600,"voting should be atleast last 1 hour");

        startTime=block.timestamp+_startTime;
        endTime=startTime+_endTime;
   
   
    }


    function getVotingStatus() public view returns (VotingStatus) {

        if(startTime==0){
            return VotingStatus.NotStarted;
        } else if(endTime>block.timestamp && stopVoting==false){
            return VotingStatus.InProgress;   
        }
        else {return VotingStatus.Ended;}
   
    }


    function announceVotingResult() external onlyCommissioner() {


        require(block.timestamp > endTime||stopVoting,"voting isnt over" );

        uint _winner=1;

        for(uint i=2; i<nextCandidateId; i++){

            if(candidateDetails[i].votes>candidateDetails[_winner].votes)
            {
                _winner=i;
            }

        }

        winner=candidateDetails[_winner].candidateAddress;
    }

    function emergencyStopVoting() public onlyCommissioner() { 
    }
}