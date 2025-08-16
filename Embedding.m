clc 
img=imread('barbara.jpg');             %Read different images 
img=imresize(img, [512 512]);
if ( size ( img,3 ) ~= 1)
    img=rgb2gray(img);
end
%Taking histogram values into an array
[pixelCounts, grayLevels] = imhist(img);
m=max(pixelCounts);
p=find(pixelCounts==m)-1;   %Pixel value with Max Freq, Array Count starts from 1

for i=0:255
    q=find(pixelCounts==i);
    if ~isempty(q)
        break;
    end
end
 minimum=256;
for i=1:size(q)
    for j=1:size(p)
        if and(p(j)~=q(i),abs(p(j)-q(i))<minimum)
            a=p(j);
            b=q(i);
            minimum=abs(p(j)-q(i));
        end
    end
end 

embed=img;
disp(a)
disp(b)
[row, col]=size(embed);
if a<b
%Shifting the histogram by 1 unit within the range [a,b]
for i=1:row
    for j=1:col
        if and(embed(i,j)>a,embed(i,j)<b)
            embed(i,j)=embed(i,j)+1;
        end
    end
end


%Message to be encoded of equal bits as the max frequency
message=randi([0 1],1,m);       %random message generated using 0,1

%Shift pixels within frequecy range by -1 unit if message bit is 0
ptr=1; 
for i=1:row
    for j=1:col
         if embed(i,j)==a
             if message(ptr)==1
                 embed(i,j)=embed(i,j)+1; 
                 ptr=ptr+1;
             else
                 ptr=ptr+1;
             end
         end
    end
end


elseif b<a
    for i=1:row
    for j=1:col
        if and(embed(i,j)<a,embed(i,j)>b)
            embed(i,j)=embed(i,j)-1;
        end
    end
    end

%Message to be encoded of equal bits as the max frequency
message=randi([0 1],1,m);       %random message generated using 0,1

%Shift pixels within frequecy range by -1 unit if message bit is 0
ptr=1; 
for i=1:row
    for j=1:col
         if embed(i,j)==a
             if message(ptr)==1
                 embed(i,j)=embed(i,j)-1; 
                 ptr=ptr+1;
             else
                 ptr=ptr+1;
             end
         end
    end
end
end


%Displaying the Images
figure,
subplot(1,2,1);
imshow(img);
title('Original Image');
subplot(1,2,2);
imshow(embed);
title('Embedded Image');
 
figure,
subplot(2,1,1);
imhist(img);
title('Histogram of Original Image');
subplot(2,1,2);
imhist(embed);
title('Histgram of Embedded Image'); 
imwrite(embed,'stego.png');

C = distributed(img); % Distribute array to workers
D = distributed(embed); % Distribute array to workers
X = gather(C);
Y = gather(D); 

Z = imabsdiff(X,Y);
figure
imshow(Z,[])
