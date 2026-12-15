// A vector initializer list concatenates the components of its scalar and
// vector arguments in order, then zero-initializes the missing trailing
// components. A component that comes from a vector argument is treated the same
// as one that comes from a scalar, so `{ 1, int2(2, 3) }` and `{ 1, 2, 3 }` both
// produce `int4(1, 2, 3, 0)`. A list with a single element calls the
// constructor that takes it, so a single scalar is broadcast.

//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type
//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-vk -output-using-type

//TEST_INPUT: set output = out ubuffer(data=[0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0], stride=4)
RWStructuredBuffer<int> output;

static const int4 kPartial = { 1, int2(2, 3) };

void store4(int slot, int4 v)
{
    output[slot * 4 + 0] = v.x;
    output[slot * 4 + 1] = v.y;
    output[slot * 4 + 2] = v.z;
    output[slot * 4 + 3] = v.w;
}

void store4FromArg(int slot, int4 v)
{
    store4(slot, v);
}

vector<T, 4> makePartial<T : __BuiltinArithmeticType>(T x, vector<T, 2> yz)
{
    return { x, yz };
}

[numthreads(1, 1, 1)]
void computeMain()
{
    // CHECK: type: int32_t

    int4 v0 = { 1, 2, 3 };
    store4(0, v0);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0

    int4 v1 = { 1, int2(2, 3) };
    store4(1, v1);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0

    int4 v2 = { int2(1, 2), 3 };
    store4(2, v2);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0

    float4 v3 = { 1.0, float2(2.0, 3.0) };
    store4(3, int4(v3));
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0

    store4(4, makePartial<int>(1, int2(2, 3)));
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0

    // An initializer list passed as an argument is first probed for viability
    // during overload resolution and then coerced for real.
    store4FromArg(5, { int2(1, 2), 3 });
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0

    int4 v6 = { 1, int2(2, 3), 4 };
    store4(6, v6);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 4

    int4 v7 = { 7 };
    store4(7, v7);
    // CHECK-NEXT: 7
    // CHECK-NEXT: 7
    // CHECK-NEXT: 7
    // CHECK-NEXT: 7

    int1 s = int1(8);
    int4 v8 = { s };
    store4(8, v8);
    // CHECK-NEXT: 8
    // CHECK-NEXT: 8
    // CHECK-NEXT: 8
    // CHECK-NEXT: 8

    int4 v9 = {};
    store4(9, v9);
    // CHECK-NEXT: 0
    // CHECK-NEXT: 0
    // CHECK-NEXT: 0
    // CHECK-NEXT: 0

    store4(10, kPartial);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0
}
