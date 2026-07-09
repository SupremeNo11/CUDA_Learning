#include <iostream>
#include "math_utils.h"

int main() {
    std::cout << "=== 数学工具库测试 ===" << std::endl;
    
    int n = 5;
    std::cout << n << "! = " << factorial(n) << std::endl;
    
    int fib_n = 10;
    std::cout << "斐波那契数列第 " << fib_n << " 项 = " << fibonacci(fib_n) << std::endl;
    
    int a = 48, b = 18;
    std::cout << "gcd(" << a << ", " << b << ") = " << gcd(a, b) << std::endl;
    
    return 0;
}
