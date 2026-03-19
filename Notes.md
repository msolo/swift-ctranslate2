# Notes

 * RUY adds int8 support on ARM.

> `cmake` does some fragile caching, so removing the whole build folder is sometimes necessary when tinkering with parameters.



## Quantizing
 * `float16` does not affect top-5 accuracy for our T5-based models.
 * `int8_float32` loses ~5% of our final top-5 accuracy.
 * https://github.com/mit-han-lab/smoothquant may improve int8, but requires investigation.
