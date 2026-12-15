// Zero-filling the missing components applies to initializer lists only. A
// conversion from a shorter vector to a longer one is still rejected, and the
// elements of a partial list keep their implicit-conversion warnings.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK,non-exhaustive):-target spirv

RWStructuredBuffer<float4> output;

[numthreads(1, 1, 1)]
void computeMain()
{
    float2 xy = float2(1, 2);

    output[0] = float4(xy);
//CHECK:               ^^ type mismatch in expression

    output[1] = (float4)xy;
//CHECK:                ^^ type mismatch in expression

    float f = 1.5;
    int4 w = { f, f, f };
//CHECK:       ^ implicit conversion not recommended
    output[2] = float4(w);
}
