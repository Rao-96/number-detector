need an android app which will have capture mode and live mode view finders and image browser. when user starts,
1) live mode by clicking capture it will automatically find numbers in the view then give its single folded digit.
2) capture mode, click capture button then show captured image and single folded digits should show on the captured image.
3) image browser mode, when browse an image then click capture, it shows single folded digits in that image

## notes:
single folded digit -: in number science 123 -> 1+2+3 = 6, 1996.11.18 -> 1+9+9+6+1+1+1+8 -> 9 
should support any number formats such as dates,currencies,decimals, etc.
digits indicated on the image view or live view finder are clickable and when click, should navigate to another screen and it should show step by step how single folded digit calculated.
each mode, give time range do multiple ocr process sessions and then do a validation on each session for each extracted values and give most likely hood value as output
use kotlin
use google mlkit for image processing for ocrs
compatible to deploy in google play store
should compatible maximum number of devices and from lowest compatible android version to up
single folded digit will be one use case, there can be additional use cases,so give interface to define new use cases easily using same app.
ex:- do calculations + - * / in adjecent numbers, extract just numbers and show(should be avaliable in this version along with primary use case), 
v1.0-> 
no login needed
primary usecase + extract numbers
all 3 modes
copy to clipboard feature for all extracted values
