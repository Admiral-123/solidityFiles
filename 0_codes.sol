







// SPDX-License-Identifier: MIT
pragma solidity ^0.8;// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;


contract Learning{

    bytes3 public a="abz";


    function modifyVal(bytes3 arg) public{
        a=arg;
    }

    function getVal(uint i) view public returns(bytes3){
        return a[i];
    }
    
}






contract learning2{


    constructor(int a){
        
    }
    function yoy(uint256 arg) public pure returns(uint256){
        return arg;
    }
}













































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract learning{

    int public x=10;
    function requireCheck(int a) public returns(int){
        require(a>0,"argument is smaller than zero");
        x=a;
        return x;
    }

    function conditional(int s) public  returns(int l){
        if(s>x){
            return s;
        }
        else{
            x=s;

            return x;
        }

        
    }
}












































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;


contract learning4{

    int public a;

    modifier requiredCondition(){
        require(a<100,"a is greater than 100");
        _;
    }

    function decVar(int arg) public{
        a=arg;
    }

    function checkVar() public view requiredCondition{
        
    }
}











































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;


contract l5{
    int public s;

    function giveNum(int f) public returns(int){
        return s=f;
    }

    function giveNum2() view private returns(int){
        return s+1;
    }

    function guveNum3() view internal returns(int){
        return s+2;
    }

    function giveNum4() view external returns(int){
        return s+3;
    }

    function callPvtFunc() view public returns(int h){
        if(s>10){
            return giveNum2();
            
        }
    }
}

 contract child is l5{

    function callInterFunc(int l) view public returns(int s){
        if(l>10){
            return guveNum3();
        }
    }

}

contract l6 is l5{
    l5 obj = new l5();

    function getF4() public view returns(int){
    return obj.giveNum4();
    }
}































































































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract l9{
    struct Student{
        string name;
        uint roll;
    }



    Student public s1; // declaration of




    function yo(string memory name, uint roll) public {
        s1.name=name;
        s1.roll=roll;

        /*

        can also use

        s1=Student(roll,num);

        */
    }


    function returnStudent() view public returns(Student memory){
        return s1;
    }

    function returnName() view public returns(string memory){

        return s1.name;

    }

}
































































































// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;




contract Vote {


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


    

    constructor() {
        electionCommission=msg.sender;      // msg.sender is a global var which gives the address of sender of contract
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
















































































// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;


contract SimpleWallet {
   
    address public owner;
    string public str;

    bool stop=false;

    constructor(address newOwner, uint timePeriod ){
        
        if(block.timestamp<=timePeriod){
            owner=newOwner ;  
        }
        else{owner=msg.sender;}
    }


    struct TransactionH{
        address from;
        address to;
        uint timestamp;
        uint amount;
        }


        TransactionH[] history;


  modifier isEmergency(){
    require(stop==false,"emergency declared");
    _;
  }

    modifier onlyOwner() {

        require(owner==msg.sender,"only owner of wallet");
        _;
    }
   
    /**Contract related functions**/
    function transferToContract() external payable isEmergency()  {

        require(block.timestamp>1721494837,"starts on 10:30");

        str="amount received";

        history.push(TransactionH({from:msg.sender,to:owner,timestamp:block.timestamp,amount:msg.value}));
       
    }

    function toggleStop() external onlyOwner {
        stop=!false;
    }

    event Transaction(address sender, uint amount);

    event  x(address sender, address receiver, uint amount);
    



    function transferToUserViaContract(address payable  _to, uint _weiAmount) external onlyOwner isEmergency() {

        require(address(this).balance>=_weiAmount,"insufficient bal");

        _to.transfer(_weiAmount);

        history.push(TransactionH({from:msg.sender,to:owner,timestamp:block.timestamp,amount:_weiAmount}));


       
    }


    function withdrawFromContract(uint _weiAmount) external onlyOwner isEmergency() {

        require(address(this).balance>=_weiAmount,"insufficient bal");

        payable (owner).transfer(_weiAmount);
       
    }


    function getContractBalanceInWei() external view returns (uint) {

        return address(this).balance;   
    }


     /**User related functions**/
    function transferToUserViaMsgValue(address  payable _to) external payable isEmergency()  {

        _to.transfer(msg.value);        // msg.value the amount sent by the sender in transaction

        emit Transaction(_to,msg.value);
       
    }


    function receiveFromUser() external payable isEmergency() {

        payable (address(this)).transfer(msg.value);

        emit x(msg.sender, owner, msg.value);
       
    }


    function getOwnerBalanceInWei() external view returns(uint){
       return owner.balance;
    }

    function emergencyWithdrawl(address payable fundReceiver, uint amount) external onlyOwner {

        require(stop==true,"emergency isnt declared");
        require(address(this).balance>=amount,"insufficient bal");

        fundReceiver.transfer(amount);



    }


    receive() external payable {
    }


    fallback() payable  external  {
        str="unknown func is called";
       
    }


}

//Add the following features
//1.List of receivers with amount
//2.List of transfers with amount


// List of transfers with amount




























































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

library math{
    function add(int a,int b) public pure returns (int){
        return a+b;
    }
}


contract l10{

    event val(int z,int y);
    function sum(int a,int b) public returns(int){

        int result = math.add(a, b);

        emit val(a,b);

        return result;

        

    }
}






























































































































// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Demo {


    struct USER{
        uint id;
        string name;
    }


    USER[] public arr;
    uint public nextID;
    

    function insert(string memory name) public {


        uint userID=nextID+1;
        
        arr.push(USER(userID,name));
        nextID++;
    }

    function read(uint id) external view returns(string memory, uint){

        for(uint i=0; i<arr.length; i++){
            if(arr[i].id==id){
                return(arr[i].name,arr[i].id);
            }
        }

        revert("User does not exist!");


    }


    function find(uint id) external view returns(USER memory){


        for(uint i=0; i<arr.length; i++){
            if(arr[i].id==id){
                return arr[i];
            }
        }

        revert("User does not exist!");
    }

}























































































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract twitter{

    struct Tweet{
        uint id;
        address author;
        string content;
        uint creationTime;
    }

    struct Message{
        uint MsgID;
        string content;
        address sender;
        address receiver;
        uint creationTime;
    }

    mapping(uint=>Tweet) public tweets;

    mapping(address=>uint[]) public tweetsOf;

    mapping(address=> Message[]) public conversations;

    mapping(address=>address[]) public followers;
    
    mapping(address=>mapping(address=>bool)) public operators;

    uint public nextTweetID;
    uint public nextMsgID;
    

    


    function _tweet(address _from, string memory _content) internal {
        require(msg.sender==_from||operators[_from][msg.sender]==true,"you arent an operator of this account");
        
        tweets[nextTweetID]=Tweet({id:nextTweetID,author:_from, content:_content,creationTime:block.timestamp });
        tweetsOf[_from].push(nextTweetID);
        nextTweetID++;
    }

    function _sendMessage(address _from, address _to, string memory _content) internal {
        
        require(msg.sender==_from||operators[_from][msg.sender]==true,"you arent an operator of this account");
        conversations[_from].push(Message({MsgID:nextMsgID, content:_content, sender:_from, receiver:_to, creationTime:block.timestamp}));
        nextMsgID++;
        
    }

    function allow(address _operator) external {
        operators[msg.sender][_operator]=true;
    }

    function disallow(address _operator) external {
        operators[msg.sender][_operator]=false;
    }

    function tweet(string memory _content) external {
        _tweet(msg.sender, _content);
    }

    function tweet(string memory _content, address _from) public {
        _tweet(_from, _content);
    }

    function sendMessage(string memory _content, address _to) public{
        _sendMessage(msg.sender, _to, _content);
    }

    function sendMessage(string memory _content,address _from, address _to) public{
        _sendMessage(_from, _to, _content);
    }

    function follow(address _followed) external {
        followers[msg.sender].push(_followed);
    }
}
























































































































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

contract news{

    struct journalist{
        uint id;
        address journalist;
        string Name;
    }

    struct news_Info{
        uint id;
        string news;
    }

    uint nextNews=1;
    uint nextJournalist=1;

    mapping(uint=>journalist) internal  journalist_Arr;
    mapping(uint=>news_Info) internal  news_Arr;

    event imfo(string u, uint s);

    function registerAsJournalist(string memory name) external{
        journalist_Arr[nextJournalist]=journalist({journalist:msg.sender, Name:name, id:nextJournalist});
        nextJournalist++;

        emit imfo(name, nextJournalist-1);

    }

    function publish(string memory newsData, uint journalistID) external {
        require(msg.sender==journalist_Arr[journalistID].journalist,"you are not auth to publish news");
        news_Arr[nextNews]=news_Info({id:nextNews, news:newsData});
        nextNews++;
    }

    function fetchNews() public view returns(string[] memory){
        
        string[] memory allNews = new string[](nextNews - 1);

        for(uint i=0; i < nextNews; i++){
            allNews[i-1] = news_Arr[i].news;
        }

        return allNews;
    }


}




















































































// SPDX-License-Identifier: MIT


pragma solidity ^0.8.20;

interface IERC20 {

    // interface provided by open-zeppelin
  
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);


    // total supply of token 
    function totalSupply() external view returns (uint256);
    // balance of an account
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 value) external returns (bool);
    // allowing someone to use our toke
    function allowance(address owner, address spender) external view returns (uint256);
    //approving someone to use our token
    function approve(address spender, uint256 value) external returns (bool);
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

contract myToken is IERC20{

    address public founder;
    uint public totalSupply = 1000; // no. of token
    mapping(address=>uint) public balanceOfUser;
    mapping(address=>mapping(address=>uint)) public allowedToken;

    constructor(){
        founder=msg.sender;
        balanceOfUser[founder]=totalSupply; // initially founder have all the tokens
    }

    function balanceOf(address account) external view returns (uint256){
        return balanceOfUser[account];
    }

    function transfer(address to, uint256 value) external returns (bool){
        require(to!=address(0),"invalid address");
        require(balanceOfUser[msg.sender]>=value,"insufficient balance");
        balanceOfUser[msg.sender]-=value;
        balanceOfUser[to]+=value;
        return true;
    }

    function allowance(address owner, address spender) external view returns (uint256){
        // ek owner ne spender ko kitna token allow kiya hai

        return allowedToken[owner][spender];    
        
        /* kis person ne kis person ko kitne token ka allowance diya hai,
        kinda like cheque */


    }

    function approve(address spender, uint256 value) external returns (bool){

        //  

        require(spender!=address(0),"invalid address");
        require(balanceOfUser[msg.sender]>=value,"insufficient balance");
        allowedToken[msg.sender][spender] = value;
        emit Approval(spender, spender, value);
        return true;

        
    }


    function transferFrom(address from, address to, uint256 value) external returns (bool){
        require(from!=address(0),"invalid address");
        require(to!=address(0),"invalid address");
        require(allowedToken[from][to]>=value,"insufficient bal.");

        balanceOfUser[from]-=value;
        balanceOfUser[to]+=value;
        emit Transfer(from, to, value);
        return true;
    }


}

















































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

abstract contract test{
    function yo() public pure virtual returns (uint);

    function lo() public pure returns (string memory){
        return "lo";
    }
}

contract testing is test{
    function yo() public pure override returns (uint){
        return 99;
    }
}

































// SPDX-License-Identifier: MIT
pragma solidity ^0.8;


contract advSolidity{

   
     function sendEther(address payable recipient) public payable {
        bool sent = recipient.send(1 ether);        // add the amount in value to send
        require(sent,"Transaction failed");
    }


}