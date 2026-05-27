## Basic usages
* To do the update
```code
bigfoot
```
* To force the update
```code
bigfoot --force
```
* To download a fresh zip and force the update
```code
bigfoot --refresh --force
```

## If you would like the script to ignore some files or add some `robocopy` options for the final `robocopy` command...

Please create a `.opts` file with all your options at your World of Warcraft\\`<_retail_ | _classic_ | _classic_era_ | _classic_titan_ >`\Interface\AddOns folder, for example:

To exclude the **GDKP**, **Auctionator** and the **EasyFrames**, The file *C:\Program Files (x86)\World of Warcraft\_classic_titan_\Interface\AddOns\\.opts*:
> /XD GDKP /XD Auctionator /XD EasyFrames

## If your WOW is not in `C:\Program Files (x86)`

You could change the `set "WOW=C:\Program Files (x86)\World of Warcraft"` at line 15 to your liking.
