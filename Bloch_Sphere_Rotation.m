function Bloch_Sphere_Rotation

%% FIGURE 
f = uifigure('Name','Bloch Sphere Sim.','Position',[300 200 750 700]);

%% 3-Dimensional Axes and Bloch-Sphere Construction
ax = uiaxes(f,'Position',[75 260 600 400]);
hold(ax,'on');
axis(ax,'equal');
grid(ax,'on');
view(ax,3);
xlim(ax,[-1 1]); ylim(ax,[-1 1]); zlim(ax,[-1 1]);
title(ax,'Bloch Sphere Rotation');

[x,y,z] = sphere(100);
surf(ax,x,y,z,'FaceAlpha',0.1,'EdgeColor','none');

plot3(ax,[-1 1],[0 0],[0 0],'k');
plot3(ax,[0 0],[-1 1],[0 0],'k');
plot3(ax,[0 0],[0 0],[-1 1],'k');

hVec = quiver3(ax,0,0,0,0,0,1,'r','LineWidth',3);

uilabel(f,'Position',[100 200 50 22],'Text','θx');
uilabel(f,'Position',[100 160 50 22],'Text','θy');
uilabel(f,'Position',[100 120 50 22],'Text','θz');

valX = uilabel(f,'Position',[580 200 120 22]);
valX.Visible = 'off';
valY = uilabel(f,'Position',[580 160 120 22]);
valY.Visible = 'off';
valZ = uilabel(f,'Position',[580 120 120 22]);
valZ.Visible = 'off';

% Sliders for {X, Y, Z} rotations and 'a' parameter
sX = uislider(f,...
    'Position',[150 210 400 3],...
    'Limits',[-pi pi],...
    'ValueChangingFcn',@updatePlot);

sY = uislider(f,...
    'Position',[150 170 400 3],...
    'Limits',[-pi pi],...
    'ValueChangingFcn',@updatePlot);

sZ = uislider(f,...
    'Position',[150 130 400 3],...
    'Limits',[-pi pi],...
    'ValueChangingFcn',@updatePlot);

sA.MajorTicks = [-1 -0.5 0 0.5 1];
sA.MajorTickLabels = {'-1','-0.5','0','0.5','1'};

uilabel(f,'Position',[80 245 70 22],'Text','a = cos(φ)');

sA = uislider(f,...
    'Position',[150 250 400 3],...
    'Limits',[-1 1],...
    'ValueChangingFcn',@updatePlot);

ticks = linspace(-pi,pi,9);

labels = {'-π','-3π/4','-π/2','-π/4','0',...
          'π/4','π/2','3π/4','π'};

sX.MajorTicks = ticks;
sX.MajorTickLabels = labels;

sY.MajorTicks = ticks;
sY.MajorTickLabels = labels;

sZ.MajorTicks = ticks;
sZ.MajorTickLabels = labels;

%%  RESET BUTTON 
uibutton(f,'Text','Reset',...
    'Position',[200 60 100 30],...
    'ButtonPushedFcn',@resetSliders);

%% ANIMATE BUTTON : For auto-rotating from -π to π
animBtn = uibutton(f,'Text','Auto Rotate',...
    'Position',[400 60 120 30],...
    'ButtonPushedFcn',@toggleAnimation);

isAnimating = false;

updatePlot();

% Update the plot  
    function updatePlot(~,~)

    % Signal parameter
    a = sA.Value;
    theta = acos(a);  % QSP rotation angle

    % Phase angles
    phi0 = sX.Value;
    phi1 = sY.Value;
    phi2 = sZ.Value;

    % 3D rotation matrices (Bloch sphere)
    Ry = @(t)[cos(t) 0 sin(t);
              0      1 0;
             -sin(t) 0 cos(t)];

    Rz = @(t)[cos(t) -sin(t) 0;
              sin(t)  cos(t) 0;
              0       0    1];

    % QSP sequence
    U = Rz(phi2) * Ry(theta) * Rz(phi1) * Ry(theta) * Rz(phi0);

    % Apply to initial state 
    v0 = [0;0;1.0];
    v = U * v0;

    % Update Bloch vector
    hVec.UData = v(1);
    hVec.VData = v(2);
    hVec.WData = v(3);
end

% Reset the plot
    function resetSliders(~,~)
        sX.Value = 0;
        sY.Value = 0;
        sZ.Value = 0;
        updatePlot();
    end

% Animating the plot 
    function toggleAnimation(btn,~)

        isAnimating = ~isAnimating;

        if isAnimating
            btn.Text = 'Stop';
            while isAnimating && isvalid(f)
                sZ.Value = sZ.Value + 0.03;
                sX.Value = sX.Value + 0.03;
                sY.Value = sY.Value + 0.03;
                updatePlot();
                pause(0.02);
                drawnow;
            end
        else
            btn.Text = 'Auto Rotate';
        end
    end
end