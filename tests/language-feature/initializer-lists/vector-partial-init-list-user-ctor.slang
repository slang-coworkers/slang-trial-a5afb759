// A vector initializer list keeps calling a user-defined constructor that takes
// each element as it is. Only a constructor that would widen a scalar element
// into several components is replaced by zero-filling the missing components.

//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type

//TEST_INPUT: set output = out ubuffer(data=[0 0 0 0 0 0 0 0], stride=4)
RWStructuredBuffer<int> output;

extension int4
{
    __init(int x, int y)
    {
        this = int4(x, y, 5, 6);
    }
}

void store4(int slot, int4 v)
{
    output[slot * 4 + 0] = v.x;
    output[slot * 4 + 1] = v.y;
    output[slot * 4 + 2] = v.z;
    output[slot * 4 + 3] = v.w;
}

[numthreads(1, 1, 1)]
void computeMain()
{
    // CHECK: type: int32_t

    int4 a = { 1, 2 };
    store4(0, a);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 5
    // CHECK-NEXT: 6

    int4 b = { 1, int2(2, 3) };
    store4(1, b);
    // CHECK-NEXT: 1
    // CHECK-NEXT: 2
    // CHECK-NEXT: 3
    // CHECK-NEXT: 0
}
