local P,R,U,H=game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("HttpService")
local lp,G=P.LocalPlayer,(gethui and gethui()) or game:GetService("CoreGui") or P.LocalPlayer:WaitForChild("PlayerGui")
if G:FindFirstChild("BlockBlastApp") then G.BlockBlastApp:Destroy() end
local function mk(c,p,par) local o=Instance.new(c); for k,v in pairs(p or {}) do o[k]=v end; o.Parent=par; return o end
local function st(o,r,col,th) if r then mk("UICorner",{CornerRadius=UDim.new(0,r)},o) end; if col then mk("UIStroke",{Color=col,Thickness=th or 1.5},o) end; return o end
local function clr(p,c) for _,x in ipairs(p:GetChildren()) do if x:IsA(c) then x:Destroy() end end end

local uid,disp=(lp and lp.UserId) or 1,(lp and (lp.DisplayName or lp.Name)) or "Player"
local function rj(f) if type(isfile)=="function" and type(readfile)=="function" and pcall(isfile,f) and isfile(f) then local ok,raw=pcall(readfile,f); if ok and type(raw)=="string" and #raw>0 then local d,dec=pcall(function() return H:JSONDecode(raw) end); if d and type(dec)=="table" then return dec end end end end
local function wj(f,t) if type(writefile)=="function" then local ok,enc=pcall(function() return H:JSONEncode(t) end); if ok and type(enc)=="string" then pcall(writefile,f,enc) end end end
local reg,chat=rj("BlockBlast_Registry.json") or {},rj("BlockBlast_Chat.json") or {}
local sReg,sChat=function() wj("BlockBlast_Registry.json",reg) end,function() wj("BlockBlast_Chat.json",chat) end
local me=reg[tostring(uid)] or {userId=uid,displayName=disp,bestScore=0,lastScore=0}
reg[tostring(uid)],me.displayName,me.lastScore=me,disp,0; me.bestScore=tonumber(me.bestScore) or 0; sReg()

local S=mk("ScreenGui",{Name="BlockBlastApp",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=999},G)
local Root=mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(14,17,25),BorderSizePixel=0},S)
local scoreLbl=mk("TextLabel",{Size=UDim2.new(0,78,0,34),Position=UDim2.new(.5,-144,0,16),BackgroundColor3=Color3.fromRGB(24,29,42),Text="0",TextColor3=Color3.fromRGB(115,225,165),Font=Enum.Font.GothamBlack,TextSize=18},Root); st(scoreLbl,10,Color3.fromRGB(54,64,88),1.5)
local lbBtn=st(mk("TextButton",{Size=UDim2.new(0,98,0,34),Position=UDim2.new(.5,-62,0,16),BackgroundColor3=Color3.fromRGB(36,44,64),Text="🏆 TOP",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBlack,TextSize=11},Root),10,Color3.fromRGB(150,195,255),1.5)
local chatBtn=st(mk("TextButton",{Size=UDim2.new(0,104,0,34),Position=UDim2.new(.5,40,0,16),BackgroundColor3=Color3.fromRGB(36,44,64),Text="💬 CHAT",TextColor3=Color3.fromRGB(220,235,255),Font=Enum.Font.GothamBlack,TextSize=11},Root),10,Color3.fromRGB(95,125,185),1.5)

local GRID,board,cells,score,combo,dragSlot,slots=8,{},{},0,0,nil,{}
local boardHolder=st(mk("Frame",{Size=UDim2.new(0,240,0,240),Position=UDim2.new(.5,-120,0,66),BackgroundColor3=Color3.fromRGB(22,26,36)},Root),16,Color3.fromRGB(54,64,88),2)
local gridFrame=mk("Frame",{Size=UDim2.new(1,-12,1,-12),Position=UDim2.new(0,6,0,6),BackgroundTransparency=1},boardHolder)
local comboLbl=mk("TextLabel",{Size=UDim2.new(0,240,0,20),Position=UDim2.new(.5,-120,0,312),BackgroundTransparency=1,Text="",TextColor3=Color3.fromRGB(255,130,195),Font=Enum.Font.GothamBlack,TextSize=12},Root)
local trayFrame=st(mk("Frame",{Size=UDim2.new(1,-48,0,74),Position=UDim2.new(0,24,1,-82),BackgroundColor3=Color3.fromRGB(20,23,32),BackgroundTransparency=.14},Root),16,Color3.fromRGB(48,56,76),1.5)

local lbPanel=st(mk("Frame",{Size=UDim2.new(1,-28,0,268),Position=UDim2.new(0,14,0,62),BackgroundColor3=Color3.fromRGB(18,22,32),Visible=false,ZIndex=90},Root),16,Color3.fromRGB(72,112,215),2)
mk("TextLabel",{Size=UDim2.new(1,-60,0,34),Position=UDim2.new(0,14,0,6),BackgroundTransparency=1,Text="LEADERBOARD",TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Color3.fromRGB(240,245,255),Font=Enum.Font.GothamBlack,TextSize=13,ZIndex=91},lbPanel)
local lbClose=st(mk("TextButton",{Size=UDim2.new(0,34,0,28),Position=UDim2.new(1,-42,0,10),BackgroundColor3=Color3.fromRGB(205,55,65),Text="X",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12,ZIndex=91},lbPanel),8)
local lbRows=mk("ScrollingFrame",{Size=UDim2.new(1,-24,1,-48),Position=UDim2.new(0,12,0,42),BackgroundTransparency=1,ScrollBarThickness=4,ZIndex=91},lbPanel)

local chatPanel=st(mk("Frame",{Size=UDim2.new(1,-28,0,268),Position=UDim2.new(0,14,0,62),BackgroundColor3=Color3.fromRGB(18,22,32),Visible=false,ZIndex=95},Root),16,Color3.fromRGB(95,165,255),2)
mk("TextLabel",{Size=UDim2.new(1,-60,0,34),Position=UDim2.new(0,14,0,6),BackgroundTransparency=1,Text="GLOBAL CHAT",TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Color3.fromRGB(240,245,255),Font=Enum.Font.GothamBlack,TextSize=13,ZIndex=96},chatPanel)
local chatClose=st(mk("TextButton",{Size=UDim2.new(0,34,0,28),Position=UDim2.new(1,-42,0,10),BackgroundColor3=Color3.fromRGB(205,55,65),Text="X",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12,ZIndex=96},chatPanel),8)
local chatFeed=st(mk("ScrollingFrame",{Size=UDim2.new(1,-24,1,-92),Position=UDim2.new(0,12,0,42),BackgroundColor3=Color3.fromRGB(13,16,24),BorderSizePixel=0,ScrollBarThickness=4,ZIndex=96},chatPanel),10)
local chatBox=st(mk("TextBox",{Size=UDim2.new(1,-88,0,36),Position=UDim2.new(0,12,1,-44),BackgroundColor3=Color3.fromRGB(28,34,48),Text="",PlaceholderText="Chat...",PlaceholderColor3=Color3.fromRGB(130,145,175),TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12,ZIndex=97},chatPanel),10,Color3.fromRGB(65,80,115),1.2)
local chatSend=st(mk("TextButton",{Size=UDim2.new(0,60,0,36),Position=UDim2.new(1,-72,1,-44),BackgroundColor3=Color3.fromRGB(65,195,115),Text="SEND",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBlack,TextSize=11,ZIndex=97},chatPanel),10)
local floatHolder=mk("Frame",{Size=UDim2.new(0,1,0,1),BackgroundTransparency=1,Visible=false,ZIndex=121},mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,ZIndex=120},Root))

local SHAPES={{{0,0}},{{0,0},{1,0}},{{0,0},{0,1}},{{0,0},{1,0},{2,0}},{{0,0},{0,1},{0,2}},{{0,0},{1,0},{2,0},{3,0}},{{0,0},{0,1},{0,2},{0,3}},{{0,0},{1,0},{0,1},{1,1}},{{0,0},{1,0},{2,0},{0,1}},{{0,0},{1,0},{2,0},{2,1}},{{0,0},{0,1},{0,2},{1,2}},{{1,0},{1,1},{1,2},{0,2}},{{0,0},{1,0},{1,1},{2,1}},{{1,0},{2,0},{0,1},{1,1}},{{0,0},{1,0},{2,0},{1,1}},{{1,0},{0,1},{1,1},{2,1}},{{0,0},{1,0},{2,0},{0,1},{1,1},{2,1}},{{0,0},{1,0},{2,0},{0,1},{0,2}},{{0,0},{1,0},{2,0},{2,1},{2,2}}}
local COLS={Color3.fromRGB(235,82,104),Color3.fromRGB(78,188,245),Color3.fromRGB(92,214,134),Color3.fromRGB(246,186,68),Color3.fromRGB(168,114,246),Color3.fromRGB(248,128,72)}
local EMPTY=Color3.fromRGB(34,40,56)
for r=1,GRID do board[r],cells[r]={},{} for c=1,GRID do cells[r][c]=st(mk("Frame",{Size=UDim2.new(1/GRID,-3,1/GRID,-3),Position=UDim2.new((c-1)/GRID,1.5,(r-1)/GRID,1.5),BackgroundColor3=EMPTY},gridFrame),5) end end

local function bnd(sh) local x0,x1,y0,y1=math.huge,-math.huge,math.huge,-math.huge; for _,o in ipairs(sh) do x0,x1,y0,y1=math.min(x0,o[1]),math.max(x1,o[1]),math.min(y0,o[2]),math.max(y1,o[2]) end; return x0,x1,y0,y1,x1-x0+1,y1-y0+1 end

local function renderChat()
	clr(chatFeed,"TextLabel"); local y=4
	for _,m in ipairs(chat) do if type(m)=="table" and type(m.text)=="string" then
		local who=tostring(m.name or m.displayName or m.sender or "Player")
		mk("TextLabel",{Size=UDim2.new(1,-12,0,18),Position=UDim2.new(0,6,0,y),BackgroundTransparency=1,Text=who..": "..m.text,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Color3.fromRGB(235,240,255),Font=Enum.Font.Gotham,TextSize=11,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=97},chatFeed); y+=20
	end end; chatFeed.CanvasSize=UDim2.new(0,0,0,y+4)
end

local function sendChat()
	local t=chatBox.Text:gsub("^%s+",""):gsub("%s+$",""); chatBox.Text=""; if #t==0 then return end
	chat[#chat+1]={name=disp,text=t:sub(1,120)}; if #chat>60 then table.remove(chat,1) end; sChat(); renderChat()
end

local function renderLB()
	clr(lbRows,"Frame"); local u={}
	for _,e in pairs(reg) do if type(e)=="table" and tonumber(e.userId) then local id=tonumber(e.userId); u[#u+1]={userId=id,displayName=tostring(e.displayName or "Player"),bestScore=tonumber(e.bestScore) or 0,lastScore=tonumber(e.lastScore) or 0,isYou=id==uid} end end
	table.sort(u,function(a,b) return a.bestScore~=b.bestScore and a.bestScore>b.bestScore or a.lastScore>a.lastScore end)
	for i,x in ipairs(u) do
		local r=st(mk("Frame",{Size=UDim2.new(1,-6,0,46),Position=UDim2.new(0,0,0,(i-1)*52),BackgroundColor3=x.isYou and Color3.fromRGB(34,46,74) or Color3.fromRGB(26,31,45),ZIndex=92},lbRows),10,x.isYou and Color3.fromRGB(110,175,255) or Color3.fromRGB(50,60,84),1.2)
		mk("TextLabel",{Size=UDim2.new(0,30,1,0),BackgroundTransparency=1,Text="#"..i,TextColor3=i==1 and Color3.fromRGB(250,200,75) or Color3.fromRGB(185,198,225),Font=Enum.Font.GothamBlack,TextSize=13,ZIndex=93},r)
		mk("TextLabel",{Size=UDim2.new(1,-120,0,18),Position=UDim2.new(0,34,0,6),BackgroundTransparency=1,Text=x.isYou and (x.displayName.." (YOU)") or x.displayName,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12,ZIndex=93},r)
		mk("TextLabel",{Size=UDim2.new(1,-120,0,14),Position=UDim2.new(0,34,0,25),BackgroundTransparency=1,Text="Run: "..x.lastScore,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=Color3.fromRGB(145,160,190),Font=Enum.Font.Gotham,TextSize=10,ZIndex=93},r)
		mk("TextLabel",{Size=UDim2.new(0,80,1,0),Position=UDim2.new(1,-88,0,0),BackgroundTransparency=1,Text=tostring(x.bestScore),TextXAlignment=Enum.TextXAlignment.Right,TextColor3=Color3.fromRGB(115,225,165),Font=Enum.Font.GothamBlack,TextSize=14,ZIndex=93},r)
	end; lbRows.CanvasSize=UDim2.new(0,0,0,#u*52)
end

local function hud() scoreLbl.Text=tostring(score); me.lastScore=score; if score>(tonumber(me.bestScore) or 0) then me.bestScore=score end; sReg(); renderLB() end
renderLB(); renderChat()
local BLUE,IDLE=Color3.fromRGB(48,112,240),Color3.fromRGB(36,44,64)
local function openPanel(w) lbPanel.Visible=w=="lb"; chatPanel.Visible=w=="chat"; lbBtn.BackgroundColor3=w=="lb" and BLUE or IDLE; chatBtn.BackgroundColor3=w=="chat" and BLUE or IDLE; if w=="lb" then renderLB() elseif w=="chat" then renderChat() end end
lbBtn.Activated:Connect(function() openPanel(not lbPanel.Visible and "lb" or nil) end)
chatBtn.Activated:Connect(function() openPanel(not chatPanel.Visible and "chat" or nil) end)
lbClose.Activated:Connect(function() openPanel(nil) end); chatClose.Activated:Connect(function() openPanel(nil) end)
chatSend.Activated:Connect(sendChat); chatBox.FocusLost:Connect(function(e) if e then sendChat() end end)

local function clrPrev() for r=1,GRID do for c=1,GRID do cells[r][c].BackgroundColor3,cells[r][c].BackgroundTransparency=board[r][c] or EMPTY,0 end end end
local function canP(sh,br,bc) for _,o in ipairs(sh) do local rr,cc=br+o[2],bc+o[1]; if rr<1 or rr>GRID or cc<1 or cc>GRID or board[rr][cc] then return false end end; return true end
local function showPrev(sh,br,bc,col) clrPrev(); if not br or not bc then return end; local ok=canP(sh,br,bc); for _,o in ipairs(sh) do local rr,cc=br+o[2],bc+o[1]; if rr>=1 and rr<=GRID and cc>=1 and cc<=GRID then cells[rr][cc].BackgroundColor3=ok and col or Color3.fromRGB(215,65,75); cells[rr][cc].BackgroundTransparency=ok and .25 or .45 end end end
local function anyMove() for _,s in ipairs(slots) do if s.piece then for r=1,GRID do for c=1,GRID do if canP(s.piece.shape,r,c) then return true end end end end end; return false end

local over=st(mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(14,16,24),BackgroundTransparency=.22,Visible=false,ZIndex=50},boardHolder),16)
mk("TextLabel",{Size=UDim2.new(1,0,0,36),Position=UDim2.new(0,0,.5,-52),BackgroundTransparency=1,Text="NO MOVES LEFT",TextColor3=Color3.fromRGB(255,115,125),Font=Enum.Font.GothamBlack,TextSize=20,ZIndex=51},over)
local overSub=mk("TextLabel",{Size=UDim2.new(1,0,0,26),Position=UDim2.new(0,0,.5,-16),BackgroundTransparency=1,Text="SCORE: 0",TextColor3=Color3.fromRGB(235,240,255),Font=Enum.Font.GothamBold,TextSize=15,ZIndex=51},over)
local restartBtn=st(mk("TextButton",{Size=UDim2.new(0,140,0,40),Position=UDim2.new(.5,-70,.5,22),BackgroundColor3=Color3.fromRGB(65,195,115),Text="PLAY AGAIN",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=13,ZIndex=51},over),12)

local function clrLines()
	local fr,fc={},{}
	for i=1,GRID do local rOk,cOk=true,true; for j=1,GRID do if not board[i][j] then rOk=false end; if not board[j][i] then cOk=false end end; if rOk then fr[#fr+1]=i end; if cOk then fc[#fc+1]=i end end
	local n=#fr+#fc; if n>0 then combo+=1; for _,r in ipairs(fr) do for c=1,GRID do board[r][c]=nil end end; for _,c in ipairs(fc) do for r=1,GRID do board[r][c]=nil end end; local bns=n*100*combo; score+=bns; comboLbl.Text=combo>1 and (n.."x CLEAR • "..combo.."x COMBO!") or (n.."x CLEAR +"..bns) else combo,comboLbl.Text=0,"" end
end

local dragPos,dragSc,tgtSc,STEP=Vector2.zero,1,1,22
local fCtr=function(p,s) return Vector2.new(p.X,p.Y-42*s) end
local function layFloat(pc,s) if not pc then return end; local x0,_,y0,_,sw,sh=bnd(pc.shape); local stp,tw,th=STEP*s,sw*STEP*s,sh*STEP*s; local tl,idx=math.max(9,stp-4),0; for _,ch in ipairs(floatHolder:GetChildren()) do if ch:IsA("Frame") then idx+=1; local o=pc.shape[idx]; if o then ch.Size,ch.Position=UDim2.new(0,tl,0,tl),UDim2.new(.5,(o[1]-x0+.5)*stp-tw/2-tl/2,.5,(o[2]-y0+.5)*stp-th/2-tl/2) end end end end
local function mkFloat(pc,s) clr(floatHolder,"Frame"); if not pc then floatHolder.Visible=false; return end; for _ in ipairs(pc.shape) do st(mk("Frame",{BackgroundColor3=pc.color,BackgroundTransparency=.26,BorderSizePixel=0,ZIndex=122},floatHolder),5,Color3.new(1,1,1),1.1) end; floatHolder.Visible=true; layFloat(pc,s or dragSc) end
local function refSlot(s) clr(s.prev,"Frame"); if not s.piece or dragSlot==s then s.btn.BackgroundColor3=Color3.fromRGB(26,30,42); return end; s.btn.BackgroundColor3=Color3.fromRGB(30,35,48); local x0,_,y0,_,sw,sh=bnd(s.piece.shape); for _,o in ipairs(s.piece.shape) do st(mk("Frame",{Size=UDim2.new(0,10,0,10),Position=UDim2.new(.5,(o[1]-x0)*12-sw*6+1,.5,(o[2]-y0)*12-sh*6+1),BackgroundColor3=s.piece.color,BorderSizePixel=0},s.prev),3) end end
local function refill() for _,s in ipairs(slots) do if s.piece then return end end; for _,s in ipairs(slots) do s.piece={shape=SHAPES[math.random(1,#SHAPES)],color=COLS[math.random(1,#COLS)]}; refSlot(s) end end
local function place(s,br,bc) if not s or not s.piece or not canP(s.piece.shape,br,bc) then return false end; for _,o in ipairs(s.piece.shape) do board[br+o[2]][bc+o[1]]=s.piece.color end; score+=#s.piece.shape*10; s.piece=nil; refSlot(s); clrLines(); clrPrev(); refill(); hud(); if not anyMove() then overSub.Text="FINAL SCORE: "..score; over.Visible=true end; return true end
local function toGrid(p,pc,s) if not pc or #pc.shape==0 then return nil,nil end; local x0,_,y0,_,sw,sh=bnd(pc.shape); local stp,fc,o0=STEP*s,fCtr(p,s),pc.shape[1]; local ax,ay=fc.X+(o0[1]-x0+.5)*stp-sw*stp/2,fc.Y+(o0[2]-y0+.5)*stp-sh*stp/2; for r=1,GRID do for c=1,GRID do local cp,cs=cells[r][c].AbsolutePosition,cells[r][c].AbsoluteSize; if ax>=cp.X and ax<=cp.X+cs.X and ay>=cp.Y and ay<=cp.Y+cs.Y then return r-o0[2],c-o0[1] end end end end
local function upSc(p) tgtSc=.72+math.clamp(math.max(0,trayFrame.AbsolutePosition.Y-p.Y)/140,0,1)*.58 end
for i=1,3 do local sf=mk("Frame",{Size=UDim2.new(1/3,-10,1,-10),Position=UDim2.new((i-1)/3,7,0,5),BackgroundTransparency=1},trayFrame); local btn=st(mk("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(30,35,48),Text="",AutoButtonColor=false},sf),11,Color3.fromRGB(58,68,92),1.5); local prev=mk("Frame",{Size=UDim2.new(1,-8,1,-8),Position=UDim2.new(0,4,0,4),BackgroundTransparency=1},btn); local sl={btn=btn,prev=prev,piece=nil}; slots[i]=sl; btn.InputBegan:Connect(function(inp) if over.Visible or not sl.piece then return end; if inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType.MouseButton1 then dragSlot=sl; dragPos,dragSc=Vector2.new(inp.Position.X,inp.Position.Y),.72; upSc(dragPos); local fc=fCtr(dragPos,dragSc); floatHolder.Position=UDim2.new(0,fc.X,0,fc.Y); mkFloat(sl.piece,dragSc); refSlot(sl) end end) end
local function syncPrev() if not dragSlot or not dragSlot.piece then return end; local r,c=toGrid(dragPos,dragSlot.piece,dragSc); if r and c then showPrev(dragSlot.piece.shape,r,c,dragSlot.piece.color) else clrPrev() end end
U.InputChanged:Connect(function(inp) if dragSlot and dragSlot.piece and (inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType.MouseMovement) then dragPos=Vector2.new(inp.Position.X,inp.Position.Y); upSc(dragPos); syncPrev() end end)
U.InputEnded:Connect(function(inp) if dragSlot and (inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType.MouseButton1) then local r,c=toGrid(dragPos,dragSlot.piece,dragSc); if r and c and dragSlot.piece then place(dragSlot,r,c) end; local d=dragSlot; dragSlot,tgtSc,floatHolder.Visible=nil,1,false; refSlot(d); clrPrev() end end)
R.RenderStepped:Connect(function(dt) if dragSlot and dragSlot.piece then dragSc+=(tgtSc-dragSc)*math.min(1,dt*18); local fc=fCtr(dragPos,dragSc); floatHolder.Position=UDim2.new(0,fc.X,0,fc.Y); layFloat(dragSlot.piece,dragSc); syncPrev() end end)
local function reset() score,combo,comboLbl.Text=0,0,""; dragSlot,floatHolder.Visible,over.Visible=nil,false,false; me.lastScore=0; sReg(); for r=1,GRID do for c=1,GRID do board[r][c]=nil end end; clrPrev(); for _,s in ipairs(slots) do s.piece=nil end; refill(); hud() end
restartBtn.Activated:Connect(reset); reset()
