// 1. Parameters
Mesh.Algorithm = 8;
Mesh.SaveAll = 0; 
D = 1.0; 
R = D / 2.0;
S = 0.8 * D;         // MUST remain small to hug the cylinder tightly
R_out = 20.0 * D; 
Z = 0.1 * D;

X_wake = Sqrt(R_out^2 - S^2);

// 2. Mesh Density Controls
N_cyl = 40;          
N_rad = 40;          
Prog_rad = 1.05;     

N_wake = 300;
Prog_wake = 1.005; 

// 3. Points
Point(1) = {0, 0, 0, 1.0}; 

Point(2) = { R*Cos(Pi/4),  R*Sin(Pi/4), 0, 1.0}; 
Point(3) = {-R*Cos(Pi/4),  R*Sin(Pi/4), 0, 1.0}; 
Point(4) = {-R*Cos(Pi/4), -R*Sin(Pi/4), 0, 1.0}; 
Point(5) = { R*Cos(Pi/4), -R*Sin(Pi/4), 0, 1.0}; 

Point(6) = { S,  S, 0, 1.0}; 
Point(7) = {-S,  S, 0, 1.0}; 
Point(8) = {-S, -S, 0, 1.0}; 
Point(9) = { S, -S, 0, 1.0}; 

Point(10) = {X_wake,  S, 0, 1.0}; 
Point(11) = {X_wake, -S, 0, 1.0};

Point(12) = {0, R_out, 0, 1.0};  
Point(13) = {-R_out, 0, 0, 1.0}; 
Point(14) = {0, -R_out, 0, 1.0}; 

// 4. Curves
Circle(1) = {2, 1, 3}; 
Circle(2) = {3, 1, 4}; 
Circle(3) = {4, 1, 5}; 
Circle(4) = {5, 1, 2}; 

Line(5) = {6, 7}; Line(6) = {7, 8}; 
Line(7) = {8, 9}; Line(8) = {9, 6};
Line(9) = {2, 6}; Line(10) = {3, 7}; 
Line(11) = {4, 8}; Line(12) = {5, 9};

Line(13) = {6, 10}; 
Line(14) = {9, 11}; 
Line(15) = {10, 11};

Circle(16) = {10, 1, 12};
Circle(17) = {12, 1, 13}; 
Circle(18) = {13, 1, 14}; 
Circle(19) = {14, 1, 11};

// 5. Surfaces
Curve Loop(1) = {-1, 9, 5, -10}; Surface(1) = {1}; 
Curve Loop(2) = {-2, 10, 6, -11}; Surface(2) = {2}; 
Curve Loop(3) = {-3, 11, 7, -12}; Surface(3) = {3}; 
Curve Loop(4) = {-4, 12, 8, -9}; Surface(4) = {4}; 
Curve Loop(5) = {8, 13, 15, -14}; Surface(5) = {5}; 

Curve Loop(6) = {16, 17, 18, 19, -14, -7, -6, -5, 13}; 
Plane Surface(6) = {6};

// 6. Meshing Rules
Transfinite Curve {1, 2, 3, 4, 5, 6, 7, 8, 15} = N_cyl;
Transfinite Curve {9, 10, 11, 12} = N_rad Using Progression Prog_rad;
Transfinite Curve {13, 14} = N_wake Using Progression Prog_wake; 

Transfinite Surface {1, 2, 3, 4};
Transfinite Surface {5} = {6, 10, 11, 9}; // EXPLICIT FIX: Prevents twisted cells
Recombine Surface {1, 2, 3, 4, 5}; 

// 7. Extrude to 3D
v1[] = Extrude {0, 0, Z} { Surface{1}; Layers{1}; Recombine; };
v2[] = Extrude {0, 0, Z} { Surface{2}; Layers{1}; Recombine; };
v3[] = Extrude {0, 0, Z} { Surface{3}; Layers{1}; Recombine; };
v4[] = Extrude {0, 0, Z} { Surface{4}; Layers{1}; Recombine; };
v5[] = Extrude {0, 0, Z} { Surface{5}; Layers{1}; Recombine; };
v6[] = Extrude {0, 0, Z} { Surface{6}; Layers{1}; Recombine; };

// 8. Physical Groups
Physical Surface("front") = {v1[0], v2[0], v3[0], v4[0], v5[0], v6[0]};
Physical Surface("back") = {1, 2, 3, 4, 5, 6};
Physical Surface("cylinder") = {v1[2], v2[2], v3[2], v4[2]};
Physical Surface("inlet") = {v6[2], v6[3], v6[4], v6[5]}; 
Physical Surface("outlet") = {v5[4]};                     
Physical Volume("internalMesh") = {v1[1], v2[1], v3[1], v4[1], v5[1], v6[1]};