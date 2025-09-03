  // DECLARACIÓN DE VARIABLES Y VALORES DEFECTO DE ESTAS
var type = "IsoData dark"; // Auto threshold para deteccion de nucleos.
var cherry_channel = 1; // canal de cherry
var gfp_channel = 2; // canal de gfp
var dapi_channel = 3; // canal del DAPI
var blursigma = 0.75; // Sigma del filtrado gaussiano
var gfp_FFT = 1;
var cherry_FFT = 1;
var dapi_FFT = 1;
var min_size = 50; // tamaño minimo de los núcleos para eliminar debris
var max_size = 250; // tamaño máximo de los núcleos para evitar agregados
var min_circ = 0; // circularidad de los núcleos
var u = 100; // umbral GFP
var m = 100; // umbral mCherry

  // CODIGO DE ANALISIS
  // Este comando crea un nuevo boton de herramienta
  macro "synaptogenesis Tool - C000D22D23D24D25D26D28D38D39D3aD3bD3cD42D43D44D45D46D48D52D54D56D62D64D66D68D69D6aD6bD6cD73D75D78D7aD7cD88D8cD92D93D94D95D96Da2Da4Da6Da8Da9DaaDabDacDb2Db4Db6Db8DbcDc3Dc5Dc8DccC000C111C222C333C444C555C666C777C888C999CaaaCbbbCcccCdddCeeeCfffD00D01D02D03D04D05D06D07D08D09D0aD0bD0cD0dD0eD0fD10D11D12D13D14D15D16D17D18D19D1aD1bD1cD1dD1eD1fD20D21D27D29D2aD2bD2cD2dD2eD2fD30D31D32D33D34D35D36D37D3dD3eD3fD40D41D47D49D4aD4bD4cD4dD4eD4fD50D51D53D55D57D58D59D5aD5bD5cD5dD5eD5fD60D61D63D65D67D6dD6eD6fD70D71D72D74D76D77D79D7bD7dD7eD7fD80D81D82D83D84D85D86D87D89D8aD8bD8dD8eD8fD90D91D97D98D99D9aD9bD9cD9dD9eD9fDa0Da1Da3Da5Da7DadDaeDafDb0Db1Db3Db5Db7Db9DbaDbbDbdDbeDbfDc0Dc1Dc2Dc4Dc6Dc7Dc9DcaDcbDcdDceDcfDd0Dd1Dd2Dd3Dd4Dd5Dd6Dd7Dd8Dd9DdaDdbDdcDddDdeDdfDe0De1De2De3De4De5De6De7De8De9DeaDebDecDedDeeDefDf0Df1Df2Df3Df4Df5Df6Df7Df8Df9DfaDfbDfcDfdDfeDff"{

  //Automatización de la apertura de imágenes
      path = getDirectory("Choose the desired folder");
      list = getFileList(path);
      for (i=0;i<list.length;i++) {
        filename = list[i];
        open(path+filename);
        }
      
      images=getList("image.titles");
		for(i=0;i<images.length;i++){
			wait(200);
			selectWindow(images[i]);
			wait(200);
			process();
		}
  //definir la funcion process
  function process() {

          //Resetea el ROI manager
          n = roiManager("count");
          	if (n!=0){
              	roiManager("Deselect");
            		roiManager("Delete");
              }

          //Asignar la imagen a una variable
          imageID = getImageID();
          name = getInfo("image.title");

          // tamaño de la imagen
          getDimensions(width, height, dummy, dummy, dummy);

          //Gaussian blur de toda la stack
          run("Gaussian Blur...", "sigma="+blursigma+" stack");

          //Convertir a composite y seleccionar display modo
          run("Make Composite", "display=Color");
          Stack.setDisplayMode("color");

          if(gfp_FFT == 1){
          	//FFT filtro sobre el canal GFP unicamente
           	Stack.setChannel(gfp_channel);
           	run("Bandpass Filter...", "filter_large=512 filter_small=3 suppress=None tolerance=5");
           	}
  		if(cherry_FFT == 1){
           	//FFT filtro sobre el canal mCherry unicamente
           	Stack.setChannel(cherry_channel);
           	run("Bandpass Filter...", "filter_large=512 filter_small=3 suppress=None tolerance=5");
            	}
        	if(dapi_FFT == 1){
            //FFT filtro sobre el canal mCherry unicamente
            	Stack.setChannel(dapi_channel);
            	run("Bandpass Filter...", "filter_large=512 filter_small=3 suppress=None tolerance=5");
            	}
            // Crop para eliminar los bordes si alguno de los filtros FFT es positivo
          if(gfp_FFT == 1 || cherry_FFT == 1 || dapi_FFT == 1){
            	makeRectangle(width/15, height/15, width/15*15, height/15*15);
            	run("Crop");
            	}
          //Autothreshold en el canal DAPI para seleccionar el background
          Stack.setChannel(dapi_channel);
          setAutoThreshold("Huang");
          run("Create Selection");
          //Medir intensidad fluorescencia y stdv del background en el canal de mCheery
          Stack.setChannel(cherry_channel);
          run("Restore Selection");
          getRawStatistics(dummy, mean, dummy, dummy, std);
          mCherry_avg_bgr = mean;
          mCherry_std__bgr = std;
          // print("mCheery_avg: " + mCherry_avg + "std: " + mCherry_std); // debug
          //Medir intensidad fluorescencia y stdv del background en el canal GFP
          Stack.setChannel(gfp_channel);
          run("Restore Selection");
          getRawStatistics(dummy, mean, dummy, dummy, std);
          GFP_avg_bgr = mean;
          GFP_std_bgr = std;
          // print("GFP_avg: " + GFP_avg + "std: " + GFP_std); // debug
          //Crear una mascara del DAPI para la segmentacion.
          //La herramienta de crear mascaras no funciona con stacks. Es necesario duplicar el canal de DAPI y deshacer seleccion
          run("Select None");
          run("Duplicate...", "duplicate channels="+dapi_channel);
          setAutoThreshold(type);
          run("Convert to Mask");
          run("Watershed");
          //Segmentar el canal DAPI utilizando esta mascara y añadir al ROI manager
          run("Analyze Particles...", "size="+min_size+"-"+max_size+" circularity="+min_circ+"-1.00 exclude add");
          close();
          //Contar el numero de ROI segmentadas que son las celulas DAPI+
          DAPI_positives = roiManager("count");
          // Inicializar contadores
          negative = 0; // doble negativas
          GFP_positive = 0; // GFP positivas
          mCherry_positive = 0; // mCherry positivas
          doble_positive = 0; // doble positivas

          //Loop sobre cada una de las ROI
          for (i=0; i<DAPI_positives; i++){
          	roiManager("select", i); // Seleccionar ROI a analizar
          	Stack.setChannel(gfp_channel); // Seleccionar canal de GFP
          	getRawStatistics(dummy, mean, dummy, dummy, std);
          	GFP_avg = mean; // Medir fluorescencia GFP
          	Stack.setChannel(cherry_channel); //Selecionar el canal de mCherry
          	getRawStatistics(dummy, mean, dummy, dummy, std);
            	mCherry_avg = mean; //Medir fluorescencia de mCherry
            	// Condicional para dobles negativos
            	if (GFP_avg<=GFP_avg_bgr+u && mCherry_avg<=mCherry_avg_bgr+m){
            		negative++;
            		run("Properties... ", "name=1_dummy position=dummy group=0 stroke=cyan width=3 fill=none");
            		roiManager("Rename", "neg_"+roiManager("index")+1);
            	}

            		// Condicional para GFP+
         		else if (GFP_avg>GFP_avg_bgr+u && mCherry_avg<=mCherry_avg_bgr+m){
         			GFP_positive++;
         			run("Properties... ", "name=1_dummy position=dummy group=0 stroke=yellow width=3 fill=none");
         			roiManager("Rename", "GFP+_"+roiManager("index")+1);
         		}

         		// Condicional para mCherry+
         		else if (GFP_avg<=GFP_avg_bgr+u && mCherry_avg>mCherry_avg_bgr+m){
         			mCherry_positive++;
         			run("Properties... ", "name=1_dummy position=dummy group=0 stroke=magenta width=3 fill=none");
         			roiManager("Rename", "Cherry+_"+roiManager("index")+1);
         		}

  			// Condicional para el resto; dobles positivas.
         		else {
            		doble_positive++;
            		run("Properties... ", "name=1_dummy position=dummy group=0 stroke=white width=3 fill=none");
            		roiManager("Rename", "GFP+_Cherry+"+roiManager("index")+1);
            	}
          }

          //Ajustar brillo y contraste y display merge
          run("Select None");
          Stack.setChannel(cherry_channel);
          run("Enhance Contrast", "saturated=0.55");
          Stack.setChannel(gfp_channel);
          run("Enhance Contrast", "saturated=0.55");
          Stack.setChannel(dapi_channel);
          run("Enhance Contrast", "saturated=0.55");
          Stack.setDisplayMode("composite");
          Stack.setActiveChannels("111");
          // Ordenar las ROI por orden alfabético
          roiManager("Sort");
          // Usar nombre como labels
          run("Labels...", "color=white font=12 show use");
          // Mostrar con labels
          roiManager("Show All with labels");

          // Imprimir resultados a una tabla
          run("Set Measurements...", "display redirect=None decimal=3");
          run("Measure");
          row = nResults-1;
          setResult("DAPI+", row, DAPI_positives);
          setResult("GFP-/mCherry-", row, negative);
          setResult("GFP+_Total", row, GFP_positive+doble_positive);
          setResult("GFP+/mCherry-", row, GFP_positive);
          setResult("mCherry+_Total", row, mCherry_positive+doble_positive);
          setResult("GFP-/mCherry+", row, mCherry_positive);
          setResult("GFP+/mCherry+", row, doble_positive);
          updateResults();
          close();
	}
