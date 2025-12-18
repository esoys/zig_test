const std = @import("std");
const expect = std.testing.expect;

// Error set wird definiert
const MathError = error{
    ZeroDivisionError,
};

pub fn main() !void {
    const y: u8 = 25;
    const z: u8 = 11;

    if (y > z) {
        std.debug.print("y({d}) > z({d})\n", .{y, z});
    }

    var i: u9 = 1;
    var j: u8 = 0;
    
    while(j <= 3) : (j += 1) {
        std.debug.print("i: {d}; j: {d}\n", .{i, j});
        if (i > 255) break;
        i *= 2;
    }

    const arr = [_]u8{'h', 'e', 'l', 'l', 'o'};
   
    for(arr, 0..) |item, index| {
        std.debug.print("index: {d} | item: {c}\n", .{index, item});
    }

    const added: u8 = add(y, z);
    std.debug.print("added result = {}\n", .{added});
    

    //try nötig weil divide ein error union zurück gibt
    const divided: i32 = try divide(20, 5);
    std.debug.print("divided result = {}\n", .{divided});

    // einfache catch version verwendet fallback im error fall
    const catchError: i32 = divide(20, -5) catch 1;
    std.debug.print("catchError fallback = {}\n", .{catchError});
    
    // block nach |err| muss benannt werden ("name_block:") damit ersatz rückgabewert möglich ist. Ende vom block muss mit "break :name_block rückgabewert" gekennzeichnet sein.
    const catchError2: i32 = divide(20, -5) catch |err| name_block: {
        std.debug.print("catchError2 abgefangen: {}\n", .{err});
        break :name_block 2; 
    };
    std.debug.print("catchError2 fallback: {}\n", .{catchError2});

    // wenn man den error wert nicht braucht kann man ihn im block auch einfach weglassen. ggez 
    const catchError3: i32 = divide(20, -5) catch blk: {
        std.debug.print("catchError3 aber der error ist mir bumms \n", .{});
        break :blk 3; 
    };
    std.debug.print("catchError3 fallback: {}\n", .{catchError3}); 

    // try gibt den Error an den Function caller weiter (in dem Fall main). Main wird so vorzeitig beendet
    //const tryError: i32 = try divide(20, -5); 
    //std.debug.print("tryError result = {}\n", .{tryError});
    
    //möglicher wert der variable muss angegeben werden: MathError!i32. Der error muss spezifiziert werden (nur !i32 reicht nicht!). alternativ typ weglassen: const ifError = divide(...)
    const ifErrorFail: MathError!i32 = divide(2, 0); 
    if (ifErrorFail) |success| {
        std.debug.print("ifError success: {}\n", .{success});
    } else |err| {
        std.debug.print("ifError fail: {}\n", .{err});
    }

    const ifErrorSuccess = divide(2, 1); 
    if (ifErrorSuccess) |success| {
        std.debug.print("ifError success: {}\n", .{success});
    } else |err| {
        std.debug.print("ifError fail: {}\n", .{err});
    }
}

fn add(x: u8, y: u8) u8 {
    return x + y;
}

// möglicher fehler kann spezifiziert werden beim rückgabewert: statt i32: MathError!i32
fn divide(x: i32, y: i32) !i32 {
   
    //errdefer wird ausgeführt bevor der Error returnt wird
    errdefer {
        // läuft nur im falle eines errors
        std.debug.print("--- errdefer in called function: Error occured ---\n", .{});
    }

    if (y <= 0) {
        return MathError.ZeroDivisionError;
    } else {
        return @divFloor(x, y);
    }
}
