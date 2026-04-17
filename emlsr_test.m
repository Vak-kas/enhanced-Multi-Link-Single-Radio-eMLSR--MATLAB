%% clear
clc;
clear;



%% 초기 실험 환경 설정
rng(1,"combRecursive");
enablePacketVisualization = true;
enableNodePerformancePlot = true;



%% 실험 변수 설정
simulationTime = 1;  %시뮬레이션 총 시간
MODE = "EMLSR"; % mode - emlsr/str 
STAs = 2; % 단말기 개수

% MLD Config
paddingDelay = 3.2e-05;
transitionDelay = 3.2e-05; 
bandAndChannelValues = [2.4 1; 5 36];


% Channel
% 수신 전력 = PathLoss + ShadowFading / ShadowFading ~ N(0, σ²) / 평균 0 dB 기준 +-5 dB 정도 랜덤 변화
shadowFading = 10; %같은 거리라도 신호 세기가 랜덤으로 변하는 정도
channelPathLoss = "enterprise"; %free-space(LOS), residential(벽/가정), enterprise(사무실/벽 많음)
% PathLossModelFcn = @, 직접 공식 작성 가능


%% WLAN 시나리오
% 시뮬레이터 생성 및 초기화
numLinks = size(bandAndChannelValues,1);
networkSimulator = wirelessNetworkSimulator.init;


%% Node 설정
%WlanLinkConfig(링크의 PHY/MAC[주파수/채널] 설정) + 송수신안테나 등

for linkIdx = 1:numLinks
    apLinkCfg(linkIdx) = wlanLinkConfig( ...
        BandAndChannel=bandAndChannelValues(linkIdx,:), ...
        NumTransmitAntennas=numLinks, ...
        NumSpaceTimeStreams=numLinks, ...
        MCS=3 ...
    );
    staLinkCfg(linkIdx) = wlanLinkConfig( ...
        BandAndChannel=bandAndChannelValues(linkIdx,:), ...
        NumTransmitAntennas=1, ...
        NumSpaceTimeStreams=1, ...
        MCS=3 ...
    ); %#ok<*SAGROW>
end


%TID Mapping
% Link 1 -> TID 0~3
% totalTIDs = 0:7;
% apLinkCfg(1).MappedTIDs  = [0 1 2 3];
% staLinkCfg(1).MappedTIDs = [0 1 2 3];
% % % 
% % % Link 2 -> TID 4~7
% apLinkCfg(2).MappedTIDs  = [4 5 6 7];
% staLinkCfg(2).MappedTIDs = [4 5 6 7];


% AP MLD 설정
apMLDCfg = wlanMultilinkDeviceConfig( ...
    Mode="AP", ...
    LinkConfig=apLinkCfg);


% STA의 EMLSR 모드 활성화
for i = 1:STAs
    staMLDCfg(i) = wlanMultilinkDeviceConfig( ...
        Mode="STA", ...
        LinkConfig=staLinkCfg, ...
        EnhancedMultilinkMode=MODE, ...
        EnhancedMultilinkPaddingDelay=paddingDelay, ...
        EnhancedMultilinkTransitionDelay=transitionDelay ...
    );
end


%% 노드 생성

% AP 생성
apMLD = wlanNode( ...
    Position=[0 0 0], ...
    Name="AP", ...
    DeviceConfig=apMLDCfg ...
    );

% STA 생성
for i = 1:STAs
    staMLD(i) = wlanNode( ...
        Position = [0*(i+1) 10*(numLinks-i) 0], ...
        Name = "STA" + i, ...
        DeviceConfig = staMLDCfg(i));
end

nodes = [apMLD staMLD];

%에러 체크
hCheckWLANNodesConfiguration(nodes) 


% AP와 STA 연결(노드 연결)
associateStations(apMLD,staMLD,FullBufferTraffic="on");




%% 채널 설정
channel = hSLSTGaxMultiFrequencySystemChannel( ...
    nodes, ...
    ShadowFadingStandardDeviation = shadowFading, ...
    PathLossModel = channelPathLoss ...
    );

addChannelModel(networkSimulator,channel.ChannelFcn);
addNodes(networkSimulator,nodes);



%% 트래픽 생성

%% 간섭

%% 시각화
if enablePacketVisualization
    packetVisObj = helperPlotPacketTransitions(nodes, simulationTime, FrequencyPlotFlag=false);
end

perfViewerObj = helperPerformanceViewer(nodes,simulationTime);

if enableNodePerformancePlot
    plotNetworkStats(perfViewerObj)
end

run(networkSimulator,simulationTime)


stats = statistics(staMLD(1));
disp(stats.MAC);