
% Simulation for Cilia distribution,2D vector_based, The A: C are differnt
% groups in the paper, then you can segemnt with cilia segmentaion code 

clc
clear

m=100  % m=20 and 100
p=0:pi./m:2.*pi 
% A:1, m=100  
 XX=sin(p)+sin(p.^2)+sin(p.^3)-sin(p.^4);
 YY=cos(p)+cos(p.^2)-cos(p.^3);
 % A:2 m=100
  %XX=sin(p.^2)-sin(p.^3)-sin(p.^4);
  %YY=cos(p.^2)-cos(p.^3).^3;
  % B:2, m=20
  %XX=sin(p.^1)-sin(p.^3)-sin(p.^2);
  %YY=cos(p.^1)-cos(p.^3).^2;

  % B:2 m=20
  % XX=sin(p.^2)-sin(p.^3)-sin(p.^4);
  % YY=cos(p.^2)-cos(p.^3).^2;
  % % C:1 ,m=100
  % XX=sin(2.*p)
   % YY=cos(3.*p).^4
  % C:2, m=100
   %XX=sin(p)
   %YY=cos(p)
   
try
z1=zeros(1,length(XX)-1);
for i=1:length(XX)
  z1(1,i)=XX(1,i+1)-XX(1,i);
end
end

try
z2=zeros(1,length(YY)-1);
for j=1:length(YY)
  z2(1,j)=(YY(1,j+1)-YY(1,j));
end
end
R=abs(z2)./abs(z1);

V=sqrt((z1.^2) + (z2.^2)); %The vector size

hold on
quiver(XX(:,1:end-1),YY(:,1:end-1),z1,z2,'b')
hold off