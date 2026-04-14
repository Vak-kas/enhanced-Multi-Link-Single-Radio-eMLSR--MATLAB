%% clear
clc;
clear;


%% 초기 실험 환경 설정
rng(1,"combRecursive");
enablePacketVisualization = true;
enableNodePerformancePlot = true;



%% 실험 변수 설정
MODE = "EMLSR";
simulationTime = 1; 
paddingDelay = 3.2e-05;
transitionDelay = 3.2e-05; 
bandAndChannelValues = [2.4 1; 5 36];

%% WLAN 시나리오
% 시뮬레이터 생성 및 초기화
networkSimulator = wirelessNetworkSimulator.init;




%% Node 설정
%WlanLinkConfig(링크의 PHY/MAC[주파수/채널] 설정) + 송수신안테나 등
numLinks = size(bandAndChannelValues,1);
for linkIdx = 1:numLinks
    apLinkCfg(linkIdx) = wlanLinkConfig(BandAndChannel=bandAndChannelValues(linkIdx,:), ...
        NumTransmitAntennas=2,NumSpaceTimeStreams=2,MCS=3);
    staLinkCfg(linkIdx) = wlanLinkConfig(BandAndChannel=bandAndChannelValues(linkIdx,:), ...
        NumTransmitAntennas=1,NumSpaceTimeStreams=1,MCS=3); %#ok<*SAGROW>
end



% AP MLD 설정
apMLDCfg = wlanMultilinkDeviceConfig(Mode="AP",LinkConfig=apLinkCfg);

% STA의 EMLSR 모드 활성화
staMLDCfg = wlanMultilinkDeviceConfig( ...
        Mode="STA", ...
        LinkConfig=staLinkCfg, ...
        EnhancedMultilinkMode=MODE, ...
        EnhancedMultilinkPaddingDelay=paddingDelay, ...
        EnhancedMultilinkTransitionDelay=transitionDelay ...
    );




% 노드 생성
apMLD = wlanNode(Position=[0 0 0],Name="AP",DeviceConfig=apMLDCfg);
staMLD = wlanNode(Position=[0 0 0; 0 10 0],Name=["STA1","STA2"],DeviceConfig=staMLDCfg);
nodes = [apMLD staMLD];

%에러 체크
hCheckWLANNodesConfiguration(nodes) 

% AP와 STA 연결(노드 연결)
associateStations(apMLD,staMLD,FullBufferTraffic="on");




%% 채널 설정
