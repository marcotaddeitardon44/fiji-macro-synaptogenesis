# fiji-macro-synaptogenesis

To use this tool it must be opened in Fiji by selecting "Plugins" -> "Macros" -> "Edit...". <br/>

Once opened, a set of variables must be adjusted in order for the macro to work:<br/>

var type = "IsoData dark"; // Auto threshold for nuclei detection.<br/>
var cherry_channel = X; // channel of the image corresponding to mCherry<br/>
var gfp_channel = X; // channel of the image corresponding to GFP<br/>
var dapi_channel = X; // channel of the image correspoinding to DAP1<br/>
var blursigma = 0.75; // Gausian blur sigma (value from 0 to 1)<br/>
var gfp_FFT = 1;<br/>
var cherry_FFT = 1;<br/>
var dapi_FFT = 1;<br/>
var min_size = X; // minimum value of each particle during segmentation. Sets the threshold to avoid counting debris as cells<br/>
var max_size = X; // maximum value of each particle during segmentation. Sets the threshold to avoid counting cellular conglomerates as cells<br/>
var min_circ = X; // Value between 0 and 1 that filters particles by circularity (1 = perfect circle)<br/>
var u = X; // Difference between the background signal and the minimum GFP signal<br/>
var m = X; // Difference between the background signal and the minimum mCherry signal<br/>

The macro contains an initial segment that allows for automatization. In order for the macro to work you must modify your Bio-formats settings twice. First when manually opening an image you must select the box "Open all series" inside the "Dataset organization" section. Then you must go to Bio-formats Plugins Configuration -> Formats -> Leica and mark the box for "Windowless" <br/>

If done correctly, analysis will start breifly after opening all images inside a folder you select in the pop-up window.<br/>

The results obtained from the use of this tool are a table with one row per series inside the .lif files and the following columns: <br/><br/>-DAPI (total cells)<br/><br/>-GFP+_Total (number of cells that express GFP)<br/><br/>-GFP+/mCherry- (cells that express GFP but do not express mCherry)<br/><br/>-GFP+/mCherry+ (cells that express both markers)<br/><br/>-mCherry+_Total (number of cells that express mCherry)<br/><br/>-GFP-/mCherry+ (cells that only express mCherry)<br/><br/>-GFP-/mCherry- (cells that do not express any markers)<br/>
