//  GraphView.m

#import "GraphView.h"

/*
 * CONSTANTES DE DISEÑO
 * =====================
 * Estos valores controlan la apariencia de las gráficas.
 */

/*
 * PADDING
 * -------
 * Espacio en píxeles alrededor de la gráfica (márgenes).
 * Es como el margen de una hoja de papel.
 */
static const CGFloat PADDING = 20.0;

/*
 * BAR_WIDTH_RATIO
 * ---------------
 * Proporción del ancho de las barras respecto al espacio disponible.
 * 0.6 significa que las barras ocupan 60% del espacio, dejando 40% para separación.
 */
static const CGFloat BAR_WIDTH_RATIO = 0.6;

/*
 * BASE_DAILY_LIMIT
 * ----------------
 * Umbral diario de consumo: 250 litros.
 */
static const double BASE_DAILY_LIMIT = 250.0;

/*
 * BASE_MONTHLY_LIMIT
 * ------------------
 * Umbral mensual de consumo: 7500 litros (250L * 30 días).
 */
static const double BASE_MONTHLY_LIMIT = 7500.0;

@implementation GraphView

/*
 * SETTERS CON REDIBUJO AUTOMÁTICO
 * ================================
 * Cuando se cambian estas propiedades, la gráfica se redibuja automáticamente.
 */

/*
 * setDataToDisplay
 * ----------------
 * Se llama automáticamente cuando se asigna un nuevo diccionario de datos.
 */
-(void)setDataToDisplay:(NSDictionary<NSString *,NSNumber *> *)dataToDisplay{
    _dataToDisplay = dataToDisplay; // Guardar el nuevo valor
    [self setNeedsDisplay:YES]; // Solicitar redibujo
}

/*
 * setGraphTitle
 * -------------
 * Se llama automáticamente cuando se asigna un nuevo título.
 */
-(void)setGraphTitle:(NSString *)graphTitle{
    _graphTitle = graphTitle; // Guardar el nuevo valor
    [self setNeedsDisplay:YES]; // Solicitar redibujo
}

/*
 * setIsWeekly
 * -----------
 * Se llama automáticamente cuando se cambia el tipo de gráfica.
 */
-(void)setIsWeekly:(BOOL)isWeekly{
    _isWeekly = isWeekly; // Guardar el nuevo valor
    [self setNeedsDisplay:YES]; // Solicitar redibujo
}

/*
 * MÉTODO: drawRect
 * ================
 * Se llama automáticamente cada vez que la vista necesita dibujarse.
 * 
 * Aquí ocurre TODA la magia del dibujo de la gráfica:
 *   1. Dibujar el fondo blanco
 *   2. Verificar si hay datos
 *   3. Calcular escalas y dimensiones
 *   4. Dibujar ejes y etiquetas
 *   5. Dibujar línea de umbral
 *   6. Dibujar las barras con sus valores
 * 
 * Parámetro:
 *   - dirtyRect: el área que necesita ser redibujada
 */
- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect]; // Siempre llamar al método padre
    
    
    // PASO 1: DIBUJAR EL FONDO BLANCO
    [[NSColor whiteColor] setFill]; // Establecer color de relleno blanco
    NSRectFill(dirtyRect); // Rellenar el área con el color
    
    // PASO 2: VERIFICAR SI HAY DATOS
    // Si no hay datos o el diccionario está vacío, mostrar mensaje
    if (!self.dataToDisplay || self.dataToDisplay.count == 0){
        NSString *noDataMessage = @"No hay datos de consumo para mostrar.";
        
        // Configurar atributos del texto
        NSMutableDictionary *attributes = [NSMutableDictionary dictionary];
        attributes[NSFontAttributeName] = [NSFont systemFontOfSize:14];
        attributes[NSForegroundColorAttributeName] = [NSColor grayColor];
        
        // Dibujar el mensaje en el centro
        [noDataMessage drawAtPoint:NSMakePoint(PADDING, self.bounds.size.height / 2 - 10) 
                    withAttributes:attributes];
        return; // Salir del método (no hay nada más que dibujar)
    }
    
    // PASO 3: PREPARAR DATOS Y CALCULAR ESCALAS
    
    // Ordenar las fechas alfabéticamente (esto también las ordena cronológicamente)
    NSArray *sortedKeys = [[self.dataToDisplay allKeys] sortedArrayUsingSelector:@selector(compare:)];
    
    // --- Calcular el TOPE de la gráfica ---
    // El tope determina hasta dónde llega el eje Y
    double baseLimit = self.isWeekly ? BASE_DAILY_LIMIT : BASE_MONTHLY_LIMIT;
    double maxValue = baseLimit; // Inicialmente, usar el tope base
    double actualMaxInArray = 0.0; // Máximo valor real en los datos
        
    // Buscar el valor máximo en los datos
    for(NSNumber *value in self.dataToDisplay.allValues){
        double consumption = [value doubleValue];
        if(consumption > actualMaxInArray) {
            actualMaxInArray = consumption;
        }
    }
    
    // Si el consumo real excede el tope base, ajustar para que quepa
    if (actualMaxInArray > baseLimit) {
        maxValue = actualMaxInArray * 1.1; // Agregar 10% de margen superior
    }
    
    // --- Calcular dimensiones de la gráfica ---
    NSInteger numberOfBars = sortedKeys.count; // Número de barras a dibujar
    CGFloat graphWidth = self.bounds.size.width - 2 * PADDING; // Ancho disponible
    CGFloat graphHeight = self.bounds.size.height - 3 * PADDING; // Alto disponible
    
    // Calcular dimensiones de cada barra
    CGFloat barSpace = graphWidth / numberOfBars; // Espacio total por barra (incluye separación)
    CGFloat barWidth = barSpace * BAR_WIDTH_RATIO; // Ancho real de la barra (60% del espacio)
    CGFloat currentX = PADDING + (barSpace - barWidth) / 2; // Posición X inicial
    
    // PASO 4: CONFIGURAR ATRIBUTOS DE TEXTO
    NSMutableDictionary *labelAttributes = [NSMutableDictionary dictionary];
    labelAttributes[NSFontAttributeName] = [NSFont systemFontOfSize:10];
    labelAttributes[NSForegroundColorAttributeName] = [NSColor grayColor];
    
    // PASO 5: DIBUJAR TÍTULO DE LA GRÁFICA
    if (self.graphTitle) {
        NSMutableDictionary *titleAttributes = [NSMutableDictionary dictionary];
        titleAttributes[NSFontAttributeName] = [NSFont boldSystemFontOfSize:14];
        titleAttributes[NSForegroundColorAttributeName] = [NSColor blackColor];
        
        // Colocar el título en la parte superior
        NSPoint titlePoint = NSMakePoint(PADDING, self.bounds.size.height - PADDING);
        [self.graphTitle drawAtPoint:titlePoint withAttributes:titleAttributes];
    }
    
    // PASO 6: DIBUJAR EJE Y Y ETIQUETAS
    
    // --- Dibujar el Eje Y (línea vertical izquierda) ---
    [[NSColor lightGrayColor] setStroke]; // Color gris claro para el eje
    NSBezierPath *yAxis = [NSBezierPath bezierPath];
    [yAxis moveToPoint:NSMakePoint(PADDING, 2 * PADDING)]; // Punto inferior
    [yAxis lineToPoint:NSMakePoint(PADDING, graphHeight + 2 * PADDING)]; // Punto superior
    [yAxis stroke]; // Dibujar la línea

    // --- Dibujar Etiqueta del Valor Máximo ---
    NSString *maxLabel = [NSString stringWithFormat:@"%.0f L", maxValue];
    [maxLabel drawAtPoint:NSMakePoint(0, graphHeight + 2 * PADDING - 5) withAttributes:labelAttributes];
    
    // PASO 7: DIBUJAR LÍNEA DE UMBRAL (solo semanal)
    // La línea de umbral es una línea roja punteada que marca los 250L
    // Solo se dibuja si es gráfica SEMANAL y si el tope es mayor que 250L
    if (self.isWeekly && maxValue > BASE_DAILY_LIMIT) {
        NSString *thresholdLabel = [NSString stringWithFormat:@"%.0f L (Umbral)", BASE_DAILY_LIMIT];
        
        // Calcular la altura de la línea (proporción del 250 respecto al tope)
        CGFloat thresholdHeight = (BASE_DAILY_LIMIT / maxValue) * graphHeight;
            
        // Dibujar línea roja punteada
        [[NSColor redColor] setStroke];
        NSBezierPath *thresholdLine = [NSBezierPath bezierPath];
        [thresholdLine moveToPoint:NSMakePoint(PADDING, thresholdHeight + 2 * PADDING)];
        [thresholdLine lineToPoint:NSMakePoint(graphWidth + PADDING, thresholdHeight + 2 * PADDING)];
        [thresholdLine setLineDash: (CGFloat[]){5.0, 5.0} count:2 phase:0.0]; // Patrón de puntos
        [thresholdLine stroke];
            
        // Dibujar etiqueta "250 L (Umbral)"
        [thresholdLabel drawAtPoint:NSMakePoint(graphWidth + PADDING - 50, thresholdHeight + 2 * PADDING + 5) 
                     withAttributes:labelAttributes];
    }
    
    // PASO 8: DIBUJAR LAS BARRAS
    // Color azul para todas las barras
    [[NSColor colorWithRed:0.2 green:0.5 blue:1.0 alpha:1.0] setFill];
        
    // Iterar sobre cada día con datos
    for(NSInteger i = 0; i < numberOfBars; i++){
        // Obtener los litros de este día
        NSNumber *liters = self.dataToDisplay[sortedKeys[i]];
        
        // Calcular la altura de la barra (proporción de los litros respecto al tope)
        CGFloat barHeight = ([liters doubleValue] / maxValue) * graphHeight;
            
        // --- Dibujar la BARRA ---
        NSRect barRect = NSMakeRect(currentX, 2 * PADDING, barWidth, barHeight);
        NSBezierPath *barPath = [NSBezierPath bezierPathWithRect:barRect];
        [barPath fill]; // Rellenar con color azul
            
        // --- Dibujar el VALOR sobre la barra ---
        NSString *valueLabel = [NSString stringWithFormat:@"%.1f", [liters doubleValue]];
        CGFloat valueLabelWidth = [valueLabel sizeWithAttributes:labelAttributes].width;
        [valueLabel drawAtPoint:NSMakePoint(currentX + (barWidth - valueLabelWidth) / 2, 
                                           barHeight + 2 * PADDING + 2) 
                 withAttributes:labelAttributes];
            
        // --- Dibujar la FECHA debajo de la barra ---
        NSString *dataLabel = sortedKeys[i]; // Fecha en formato "dd/MM"
        CGFloat dateLabelWidth = [dataLabel sizeWithAttributes:labelAttributes].width;
        [dataLabel drawAtPoint:NSMakePoint(currentX + (barWidth - dateLabelWidth) / 2, PADDING) 
                withAttributes:labelAttributes];
            
        // Avanzar a la siguiente posición X
        currentX += barSpace;
    }
}

@end
