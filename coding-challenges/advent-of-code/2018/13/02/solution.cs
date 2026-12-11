using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

class Cart(int x, int y, int direction) {
    public int X=x, Y=y, Direction=direction, Turn=0;
    public bool Alive=true;
}

class Solution {
    static string Solve(string source, bool last=true) {
        var tracks=new Dictionary<(int,int),char>();
        var carts=new List<Cart>();
        var lines=source.Replace("\r", "").TrimEnd('\n').Split('\n');
        for(int y=0;y<lines.Length;y++) for(int x=0;x<lines[y].Length;x++) {
            char ch=lines[y][x];
            int d="^>v<".IndexOf(ch);
            if(d>=0) { carts.Add(new Cart(x,y,d)); ch=d%2==0?'|':'-'; }
            if(!" -|/\\+".Contains(ch)) throw new ArgumentException("Invalid track");
            if(ch!=' ') tracks[(x,y)]=ch;
        }
        if(carts.Count==0) throw new ArgumentException("No carts");
        var seen=new HashSet<string>();
        while(true) {
            var live=carts.Where(c=>c.Alive).OrderBy(c=>c.Y).ThenBy(c=>c.X).ToList();
            if(last && live.Count==1) return $"{live[0].X},{live[0].Y}";
            if(live.Count==0) throw new InvalidOperationException("No surviving cart");
            string state=string.Join(";",live.Select(c=>$"{c.X},{c.Y},{c.Direction},{c.Turn}"));
            if(!seen.Add(state)) throw new InvalidOperationException("No terminating collision");
            var occupied=live.ToDictionary(c=>(c.X,c.Y));
            foreach(var c in live) {
                if(!c.Alive) continue;
                occupied.Remove((c.X,c.Y));
                var (dx,dy)=new (int,int)[]{(0,-1),(1,0),(0,1),(-1,0)}[c.Direction];
                c.X+=dx; c.Y+=dy;
                if(!tracks.TryGetValue((c.X,c.Y),out char track)) throw new ArgumentException("Cart left track");
                if(occupied.Remove((c.X,c.Y),out var other)) {
                    c.Alive=other.Alive=false;
                    if(!last) return $"{c.X},{c.Y}";
                    continue;
                }
                if(track=='/') c.Direction^=1;
                if(track=='\\') c.Direction=3-c.Direction;
                if(track=='+') { c.Direction=(c.Direction+c.Turn+3)%4; c.Turn=(c.Turn+1)%3; }
                occupied[(c.X,c.Y)]=c;
            }
        }
    }
    static void Main() {
        const string sample="/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/";
        if(Solve(sample,false)!="2,0" || Solve(sample)!="6,4" || Solve("><",false)!="1,0" || Solve(">><")!="1,0") throw new Exception("Assertion failed");
        Console.WriteLine("C#: "+Solve(File.ReadAllText("../input.txt")));
    }
}
