import serial
import matplotlib.pyplot as plt
import math

def entropy(dist):
    s = 0
    for ci in dist:
        pi = ci/sum(dist)
        if(pi!=0):
            s += pi*math.log(pi,2)
        
    return -s

def arnold_cat(x, y):
    return ((2*x + y)%256,(x + y)%256)
 
ser = serial.Serial(input("Digite o nome da porta:"), 9600)
while True:
	N = int(input("Digite quantas transformacoes voce deseja:"))
	if N == 0:
		exit()
	Nser = N if N<256 else 255
	ser.write(Nser.to_bytes()) #escreve no serial byte deferente a entrada do teclado

	gatos = []      #entrada crua do serial, gerara o grafico de ruido
	dist = [0]*256  #distribuicao, gerara o histograma
	scatx = []      #todos os pontos X, gerara o grafico de pontos
	scaty = []      #todos os pontos Y, gerara o grafico de pontos
	x = 0           #X atual
	y = 0           #Y atual

	for i in range(Nser):
		x = int(ser.read()[0])
		y = int(ser.read()[0])
		gatos.append(x)
		gatos.append(y)
		dist[x]+=1
		dist[y]+=1
		scatx.append(x)
		scaty.append(y)

	for i in range(N-255 if N-255>0 else 0):
		x, y = arnold_cat(x, y)
		gatos.append(x)
		gatos.append(y)
		dist[x]+=1
		dist[y]+=1
		scatx.append(x)
		scaty.append(y)

	fig, axes = plt.subplots(nrows=2, ncols=2, sharex=False, sharey=False)
	ax1, ax2, ax3, ax4 = axes.flatten()

	ax1.bar(range(256), dist, color='red') 
	ax2.plot(gatos, 'b')
	ax2.set_xlim((0,50))
	ax3.axis('off')
	ax3.text(0,0.25,f'Xo: {gatos[0]}')
	ax3.text(0,0.5,f'Yo: {gatos[1]}')
	ax3.text(0,0.75,f'Entropia: {(entropy(dist)):.4f}')
	ax4.scatter(scatx, scaty)
	plt.show()
ser.close()

