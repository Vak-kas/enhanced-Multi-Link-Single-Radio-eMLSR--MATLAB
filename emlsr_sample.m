clc;
clear;
%% 실험 초기 환경 설정
rng(1,"combRecursive");


simulationTime = 1;
enablePacketVisualization = true;
enableNodePerformancePlot = true;



%% WLAN 시나리오
% 시뮬레이터 생성 및 초기화
networkSimulator = wirelessNetworkSimulator.init;


% 링크 변수 설정
bandAndChannelValues = [2.4 1; 5 36];
numLinks = size(bandAndChannelValues,1);

% WlanLinkConfig(링크의 PHY/MAC[주파수/채널] 설정) + 송수신안테나 등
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
        EnhancedMultilinkMode="EMLSR", ...
        EnhancedMultilinkPaddingDelay=3.2e-05, ...
        EnhancedMultilinkTransitionDelay=3.2e-05 ...
    );


% 노드 생성
apMLD = wlanNode(Position=[0 0 0],Name="AP",DeviceConfig=apMLDCfg);
staMLD = wlanNode(Position=[0 0 0; 0 10 0],Name=["STA1","STA2"],DeviceConfig=staMLDCfg);
nodes = [apMLD staMLD];
% nodes = 1*3 wlanNode array


hCheckWLANNodesConfiguration(nodes) %에러 체크


% AP와 STA 연결(노드 연결)
associateStations(apMLD,staMLD,FullBufferTraffic="on");





%% 채널 설정
channel = hSLSTGaxMultiFrequencySystemChannel(nodes);
% disp(channel)




%% 시뮬레이션
addChannelModel(networkSimulator,channel.ChannelFcn);
addNodes(networkSimulator,nodes);


% 패킷 보기 설정
% -> 패킷 상태(TX/RX/대기/전환)를 시간 축으로 시각화하는 객체 생성
if enablePacketVisualization
    packetVisObj = helperPlotPacketTransitions(nodes, simulationTime, FrequencyPlotFlag=false);
end

perfViewerObj = helperPerformanceViewer(nodes,simulationTime);

if enableNodePerformancePlot
    plotNetworkStats(perfViewerObj)
end

run(networkSimulator,simulationTime)



%% 시뮬레이션 결과 출력

if enableNodePerformancePlot
    plotNetworkStats(perfViewerObj)
end


hCompareMLOvsNonMLOThroughput